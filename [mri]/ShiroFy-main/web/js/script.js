// Elementos DOM
const container = document.getElementById('spotify-container');
const homeBtn = document.getElementById('home-btn');
const searchBtnNav = document.getElementById('search-btn-nav');
const libraryBtn = document.getElementById('library-btn');
const closeBtn = document.getElementById('close-btn');

const homeView = document.getElementById('home-view');
const searchView = document.getElementById('search-view');
const libraryView = document.getElementById('library-view');

const searchInput = document.getElementById('search-input');
const searchResults = document.getElementById('search-results');
const playlistGrid = document.getElementById('playlist');

const playPauseBtn = document.getElementById('play-pause-btn');
const prevBtn = document.getElementById('prev-btn');
const nextBtn = document.getElementById('next-btn');
const shuffleBtn = document.getElementById('shuffle-btn');
const repeatBtn = document.getElementById('repeat-btn');
const likeBtn = document.getElementById('like-btn');

const seekBar = document.getElementById('seek-bar');
const volumeBar = document.getElementById('volume-bar');
const currentTimeDisplay = document.getElementById('current-time');
const durationDisplay = document.getElementById('duration');

const playerAlbumArt = document.getElementById('player-album-art');
const playerTrackTitle = document.getElementById('player-track-title');
const playerTrackArtist = document.getElementById('player-track-artist');
const progressFill = document.getElementById('progress-fill');

// Variáveis de estado
let isPlaying = false;
let currentTrackIndex = -1;
let playlist = [];
let searchResultsData = [];
let youtubePlayer = null;
let playerReady = false;
let youtubeAPIReady = false;
let isShuffleOn = false;
let isRepeatOn = false;
let likedSongs = [];
let playHistory = [];
let queue = [];
let savedPlaylists = [];
let currentPlaylistName = 'Minha Playlist';
let repeatMode = 0; // 0 = off, 1 = all, 2 = one
let visualizerActive = false;
let lyrics = null;

// Callback quando a API do YouTube está pronta
function onYouTubeIframeAPIReady() {
    youtubeAPIReady = true;
    console.log('YouTube API carregada');
}

// Função para enviar dados para o cliente Lua
function post(event, data = {}) {
    return fetch(`https://ShiroFy/${event}`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify(data)
    }).then(resp => {
        // Verifica se a resposta tem conteúdo
        return resp.text().then(text => {
            if (!text || text.trim() === '') {
                return {};
            }
            try {
                return JSON.parse(text);
            } catch (e) {
                console.log(`Erro ao parsear JSON de ${event}:`, text);
                return {};
            }
        });
    }).catch(err => {
        // Ignora erros de rede esperados no NUI
        if (err.message && !err.message.includes('Failed to fetch')) {
            console.log(`Erro no post ${event}:`, err);
        }
        return {};
    });
}

// Função para formatar tempo
function formatTime(seconds) {
    if (isNaN(seconds) || seconds === 0) return '0:00';
    const minutes = Math.floor(seconds / 60);
    const secs = Math.floor(seconds % 60);
    return `${minutes}:${secs < 10 ? '0' : ''}${secs}`;
}

// Navegação entre views
function switchView(view) {
    document.querySelectorAll('.view').forEach(v => v.classList.remove('active'));
    document.querySelectorAll('.nav-btn').forEach(btn => btn.classList.remove('active'));
    
    view.classList.add('active');
}

homeBtn.addEventListener('click', () => {
    switchView(homeView);
    homeBtn.classList.add('active');
});

searchBtnNav.addEventListener('click', () => {
    switchView(searchView);
    searchBtnNav.classList.add('active');
    searchInput.focus();
});

libraryBtn.addEventListener('click', () => {
    switchView(libraryView);
    libraryBtn.classList.add('active');
    renderPlaylist();
});

closeBtn.addEventListener('click', () => {
    container.style.display = 'none';
    post('closeSpotify').catch(err => console.log('Erro ao fechar:', err));
});

// YouTube Player
function initYouTubePlayer(videoId) {
    if (!youtubeAPIReady) {
        setTimeout(() => initYouTubePlayer(videoId), 100);
        return;
    }
    
    if (youtubePlayer) {
        try {
            youtubePlayer.destroy();
        } catch (e) {
            console.log('Erro ao destruir player:', e);
        }
    }
    
    const container = document.getElementById('youtube-player-container');
    if (container) {
        container.innerHTML = '<div id="youtube-player"></div>';
    }
    
    try {
        youtubePlayer = new YT.Player('youtube-player', {
            height: '0',
            width: '0',
            videoId: videoId,
            playerVars: {
                'autoplay': 1,
                'controls': 0,
                'disablekb': 1,
                'fs': 0,
                'modestbranding': 1,
                'playsinline': 1,
                'rel': 0
            },
            events: {
                'onReady': onPlayerReady,
                'onStateChange': onPlayerStateChange,
                'onError': onPlayerError
            }
        });
    } catch (e) {
        console.error('Erro ao criar player:', e);
    }
}

function onPlayerReady(event) {
    playerReady = true;
    event.target.playVideo();
}

function onPlayerStateChange(event) {
    if (event.data === YT.PlayerState.ENDED) {
        nextTrack();
    } else if (event.data === YT.PlayerState.PLAYING) {
        isPlaying = true;
        playPauseBtn.innerHTML = '<i class="fas fa-pause"></i>';
        updateProgress();
    } else if (event.data === YT.PlayerState.PAUSED) {
        isPlaying = false;
        playPauseBtn.innerHTML = '<i class="fas fa-play"></i>';
    }
}

function onPlayerError(event) {
    console.error('Erro no player:', event.data);
    playerTrackTitle.textContent = 'Erro ao reproduzir';
    isPlaying = false;
    playPauseBtn.innerHTML = '<i class="fas fa-play"></i>';
}

function updateProgress() {
    if (youtubePlayer && playerReady && isPlaying) {
        const currentTime = youtubePlayer.getCurrentTime();
        const duration = youtubePlayer.getDuration();
        
        if (duration > 0) {
            const progressPercent = (currentTime / duration) * 100;
            seekBar.value = progressPercent;
            progressFill.style.width = progressPercent + '%';
            currentTimeDisplay.textContent = formatTime(currentTime);
            durationDisplay.textContent = formatTime(duration);
        }
        
        requestAnimationFrame(updateProgress);
    }
}

function extractVideoId(url) {
    const regex = /(?:youtube\.com\/watch\?v=|youtu\.be\/)([^&\n?#]+)/;
    const match = url.match(regex);
    return match ? match[1] : null;
}

// Controles de reprodução
function playTrack(index) {
    if (index >= 0 && index < playlist.length) {
        currentTrackIndex = index;
        const track = playlist[currentTrackIndex];
        
        playerTrackTitle.textContent = track.title;
        playerTrackArtist.textContent = track.artist;
        playerAlbumArt.src = track.thumbnail || 'img/default_album.png';
        
        // Adiciona ao histórico
        addToHistory(track);
        
        // Atualiza botão de curtir
        const isLiked = likedSongs.find(s => s.videoId === track.videoId);
        if (isLiked) {
            likeBtn.innerHTML = '<i class="fas fa-heart"></i>';
            likeBtn.classList.add('active');
        } else {
            likeBtn.innerHTML = '<i class="far fa-heart"></i>';
            likeBtn.classList.remove('active');
        }
        
        const videoId = track.videoId || extractVideoId(track.url);
        
        if (videoId) {
            if (!playerReady || !youtubePlayer) {
                initYouTubePlayer(videoId);
            } else {
                youtubePlayer.loadVideoById(videoId);
            }
            
            isPlaying = true;
            playPauseBtn.innerHTML = '<i class="fas fa-pause"></i>';
            
            // Atualiza home view
            updateCurrentPlaying(track);
            
            // Atualiza recomendações
            renderRecommendations();
            
            // Notifica o cliente Lua
            post('trackChange', {
                url: track.url,
                title: track.title,
                artist: track.artist,
                videoId: videoId,
                isPlaying: true
            });
        }
    }
}

function togglePlayPause() {
    if (currentTrackIndex === -1 && playlist.length > 0) {
        playTrack(0);
        return;
    }
    
    if (youtubePlayer && playerReady) {
        if (isPlaying) {
            youtubePlayer.pauseVideo();
            playPauseBtn.innerHTML = '<i class="fas fa-play"></i>';
            isPlaying = false;
            
            post('trackChange', { isPlaying: false });
        } else {
            youtubePlayer.playVideo();
            playPauseBtn.innerHTML = '<i class="fas fa-pause"></i>';
            isPlaying = true;
            
            post('trackChange', {
                url: playlist[currentTrackIndex].url,
                title: playlist[currentTrackIndex].title,
                artist: playlist[currentTrackIndex].artist,
                isPlaying: true
            });
        }
    }
}

function nextTrack() {
    // Verifica se há músicas na fila
    if (queue.length > 0) {
        const nextTrack = queue.shift();
        addToPlaylist(nextTrack);
        playTrack(playlist.length - 1);
        renderQueue();
        return;
    }
    
    if (playlist.length === 0) return;
    
    // Modo repeat one
    if (repeatMode === 2) {
        playTrack(currentTrackIndex);
        return;
    }
    
    if (isShuffleOn) {
        currentTrackIndex = Math.floor(Math.random() * playlist.length);
    } else {
        currentTrackIndex = (currentTrackIndex + 1) % playlist.length;
    }
    
    playTrack(currentTrackIndex);
}

function prevTrack() {
    if (playlist.length === 0) return;
    currentTrackIndex = (currentTrackIndex - 1 + playlist.length) % playlist.length;
    playTrack(currentTrackIndex);
}

function stopMusic() {
    if (youtubePlayer && playerReady) {
        youtubePlayer.stopVideo();
    }
    
    isPlaying = false;
    playPauseBtn.innerHTML = '<i class="fas fa-play"></i>';
    playerTrackTitle.textContent = 'Nenhuma música';
    playerTrackArtist.textContent = 'Selecione uma música';
    playerAlbumArt.src = 'img/default_album.png';
    currentTrackIndex = -1;
    
    post('trackChange', { isPlaying: false });
}

// Event Listeners
playPauseBtn.addEventListener('click', togglePlayPause);
nextBtn.addEventListener('click', nextTrack);
prevBtn.addEventListener('click', prevTrack);

shuffleBtn.addEventListener('click', () => {
    isShuffleOn = !isShuffleOn;
    shuffleBtn.classList.toggle('active', isShuffleOn);
});

repeatBtn.addEventListener('click', () => {
    repeatMode = (repeatMode + 1) % 3;
    
    if (repeatMode === 0) {
        repeatBtn.classList.remove('active');
        repeatBtn.innerHTML = '<i class="fas fa-redo"></i>';
    } else if (repeatMode === 1) {
        repeatBtn.classList.add('active');
        repeatBtn.innerHTML = '<i class="fas fa-redo"></i>';
    } else {
        repeatBtn.classList.add('active');
        repeatBtn.innerHTML = '<i class="fas fa-redo"></i><span style="font-size: 10px; position: absolute; bottom: 2px;">1</span>';
    }
});

likeBtn.addEventListener('click', () => {
    if (currentTrackIndex >= 0) {
        const track = playlist[currentTrackIndex];
        const index = likedSongs.findIndex(s => s.videoId === track.videoId);
        
        if (index >= 0) {
            likedSongs.splice(index, 1);
            likeBtn.innerHTML = '<i class="far fa-heart"></i>';
            likeBtn.classList.remove('active');
            showNotification('Removido dos favoritos', 'info');
        } else {
            likedSongs.push(track);
            likeBtn.innerHTML = '<i class="fas fa-heart"></i>';
            likeBtn.classList.add('active');
            showNotification('Adicionado aos favoritos', 'success');
        }
        
        saveLikedSongs();
    }
});

seekBar.addEventListener('input', (e) => {
    if (youtubePlayer && playerReady) {
        const duration = youtubePlayer.getDuration();
        const seekTime = (e.target.value / 100) * duration;
        youtubePlayer.seekTo(seekTime, true);
        progressFill.style.width = e.target.value + '%';
    }
});

volumeBar.addEventListener('input', (e) => {
    if (youtubePlayer && playerReady) {
        youtubePlayer.setVolume(e.target.value);
    }
});

// Busca
let searchTimeout;
searchInput.addEventListener('input', (e) => {
    clearTimeout(searchTimeout);
    const query = e.target.value.trim();
    
    if (query.length >= 3) {
        searchTimeout = setTimeout(() => {
            searchMusic(query);
        }, 500);
    } else {
        searchResults.innerHTML = '';
    }
});

async function searchMusic(query) {
    searchResults.innerHTML = '<div class="empty-state"><i class="fas fa-spinner fa-spin"></i><p>Buscando...</p></div>';
    
    try {
        const results = await post('searchMusic', { query });
        
        if (results && results.length > 0) {
            searchResultsData = results;
            renderSearchResults();
        } else {
            searchResults.innerHTML = '<div class="empty-state"><i class="fas fa-search"></i><p>Nenhum resultado encontrado</p><span>Tente outra busca</span></div>';
        }
    } catch (error) {
        console.error('Erro na busca:', error);
        searchResults.innerHTML = '<div class="empty-state"><i class="fas fa-exclamation-triangle"></i><p>Erro ao buscar</p><span>Tente novamente</span></div>';
    }
}

function renderSearchResults() {
    searchResults.innerHTML = '';
    
    searchResultsData.forEach((track, index) => {
        const item = document.createElement('div');
        item.className = 'search-result-item';
        item.innerHTML = `
            <img src="${track.thumbnail}" alt="${track.title}" class="result-thumbnail">
            <div class="result-info">
                <div class="result-title">${track.title}</div>
                <div class="result-artist">${track.artist}</div>
            </div>
            <button class="add-to-playlist-btn">
                <i class="fas fa-plus"></i>
            </button>
        `;
        
        const addBtn = item.querySelector('.add-to-playlist-btn');
        addBtn.addEventListener('click', (e) => {
            e.stopPropagation();
            addToPlaylist(track);
            addBtn.innerHTML = '<i class="fas fa-check"></i>';
            setTimeout(() => {
                addBtn.innerHTML = '<i class="fas fa-plus"></i>';
            }, 1000);
        });
        
        item.addEventListener('click', () => {
            addToPlaylist(track);
            playTrack(playlist.length - 1);
        });
        
        searchResults.appendChild(item);
    });
}

function addToPlaylist(track) {
    if (!playlist.find(t => t.videoId === track.videoId)) {
        playlist.push(track);
    }
}

function renderPlaylist() {
    playlistGrid.innerHTML = '';
    
    if (playlist.length === 0) {
        playlistGrid.innerHTML = '<div class="empty-state"><i class="fas fa-music"></i><p>Sua biblioteca está vazia</p><span>Adicione músicas para começar</span></div>';
        return;
    }
    
    playlist.forEach((track, index) => {
        const item = document.createElement('div');
        item.className = 'playlist-item';
        if (index === currentTrackIndex) {
            item.classList.add('active');
        }
        
        item.innerHTML = `
            <img src="${track.thumbnail}" alt="${track.title}">
            <div class="playlist-item-title">${track.title}</div>
            <div class="playlist-item-artist">${track.artist}</div>
            <button class="playlist-item-remove">
                <i class="fas fa-times"></i>
            </button>
        `;
        
        const removeBtn = item.querySelector('.playlist-item-remove');
        removeBtn.addEventListener('click', (e) => {
            e.stopPropagation();
            removeFromPlaylist(index);
        });
        
        item.addEventListener('click', () => {
            playTrack(index);
        });
        
        playlistGrid.appendChild(item);
    });
}

function removeFromPlaylist(index) {
    playlist.splice(index, 1);
    if (currentTrackIndex === index) {
        stopMusic();
    } else if (currentTrackIndex > index) {
        currentTrackIndex--;
    }
    renderPlaylist();
}

function updateCurrentPlaying(track) {
    const currentPlaying = document.getElementById('current-playing');
    currentPlaying.innerHTML = `
        <div style="display: flex; gap: 24px; align-items: center;">
            <img src="${track.thumbnail}" style="width: 200px; height: 200px; border-radius: 8px; object-fit: cover;">
            <div>
                <h2 style="font-size: 48px; font-weight: 900; margin-bottom: 8px;">${track.title}</h2>
                <p style="font-size: 24px; color: #b3b3b3;">${track.artist}</p>
            </div>
        </div>
    `;
}

// Listener para mensagens do cliente Lua
window.addEventListener('message', (event) => {
    const item = event.data;
    
    if (item.action === 'open') {
        container.style.display = 'flex';
        // Foca no input de busca se estiver na aba de busca
        if (searchView.classList.contains('active')) {
            searchInput.focus();
        }
    } else if (item.action === 'close') {
        container.style.display = 'none';
    } else if (item.action === 'updateOwnVolume') {
        // Atualiza o volume da própria música baseado na distância
        if (youtubePlayer && playerReady) {
            const baseVolume = volumeBar.value || 100;
            const adjustedVolume = baseVolume * item.volume;
            youtubePlayer.setVolume(adjustedVolume);
        }
    } else if (item.action === 'update3DVolume') {
        // Atualiza volume de outras sessões (implementação futura se necessário)
    } else if (item.action === 'remove3DSession') {
        // Remove sessão 3D (implementação futura se necessário)
    }
});

// Sistema de Playlists Salvas
function savePlaylist() {
    const name = prompt('Nome da playlist:', currentPlaylistName);
    if (name && playlist.length > 0) {
        const existingIndex = savedPlaylists.findIndex(p => p.name === name);
        const playlistData = {
            name: name,
            tracks: [...playlist],
            createdAt: Date.now(),
            thumbnail: playlist[0]?.thumbnail || 'img/default_album.png'
        };
        
        if (existingIndex >= 0) {
            savedPlaylists[existingIndex] = playlistData;
        } else {
            savedPlaylists.push(playlistData);
        }
        
        localStorage.setItem('ShiroFy-playlists', JSON.stringify(savedPlaylists));
        showNotification('Playlist salva!', 'success');
        renderSavedPlaylists();
    }
}

function loadPlaylist(playlistData) {
    playlist = [...playlistData.tracks];
    currentPlaylistName = playlistData.name;
    renderPlaylist();
    showNotification(`Playlist "${playlistData.name}" carregada!`, 'success');
}

function deletePlaylist(index) {
    if (confirm(`Deletar playlist "${savedPlaylists[index].name}"?`)) {
        savedPlaylists.splice(index, 1);
        localStorage.setItem('ShiroFy-playlists', JSON.stringify(savedPlaylists));
        renderSavedPlaylists();
        showNotification('Playlist deletada!', 'success');
    }
}

function renderSavedPlaylists() {
    const container = document.getElementById('saved-playlists');
    if (!container) return;
    
    container.innerHTML = '';
    
    if (savedPlaylists.length === 0) {
        container.innerHTML = '<div class="empty-state"><i class="fas fa-folder-open"></i><p>Nenhuma playlist salva</p></div>';
        return;
    }
    
    savedPlaylists.forEach((pl, index) => {
        const item = document.createElement('div');
        item.className = 'playlist-card';
        item.innerHTML = `
            <img src="${pl.thumbnail}" alt="${pl.name}">
            <div class="playlist-card-info">
                <div class="playlist-card-title">${pl.name}</div>
                <div class="playlist-card-count">${pl.tracks.length} músicas</div>
            </div>
            <button class="playlist-card-delete" data-index="${index}">
                <i class="fas fa-trash"></i>
            </button>
        `;
        
        item.addEventListener('click', (e) => {
            if (!e.target.closest('.playlist-card-delete')) {
                loadPlaylist(pl);
                switchView(libraryView);
                libraryBtn.classList.add('active');
            }
        });
        
        const deleteBtn = item.querySelector('.playlist-card-delete');
        deleteBtn.addEventListener('click', (e) => {
            e.stopPropagation();
            deletePlaylist(index);
        });
        
        container.appendChild(item);
    });
}

// Sistema de Fila
function addToQueue(track) {
    queue.push(track);
    showNotification('Adicionado à fila', 'success');
    renderQueue();
}

function renderQueue() {
    const container = document.getElementById('queue-list');
    if (!container) return;
    
    container.innerHTML = '';
    
    if (queue.length === 0) {
        container.innerHTML = '<div class="empty-state"><i class="fas fa-list"></i><p>Fila vazia</p></div>';
        return;
    }
    
    queue.forEach((track, index) => {
        const item = document.createElement('div');
        item.className = 'queue-item';
        item.innerHTML = `
            <img src="${track.thumbnail}" alt="${track.title}">
            <div class="queue-item-info">
                <div class="queue-item-title">${track.title}</div>
                <div class="queue-item-artist">${track.artist}</div>
            </div>
            <button class="queue-item-remove" data-index="${index}">
                <i class="fas fa-times"></i>
            </button>
        `;
        
        const removeBtn = item.querySelector('.queue-item-remove');
        removeBtn.addEventListener('click', () => {
            queue.splice(index, 1);
            renderQueue();
        });
        
        container.appendChild(item);
    });
}

// Sistema de Histórico
function addToHistory(track) {
    playHistory.unshift({
        ...track,
        playedAt: Date.now()
    });
    
    if (playHistory.length > 50) {
        playHistory = playHistory.slice(0, 50);
    }
    
    localStorage.setItem('ShiroFy-history', JSON.stringify(playHistory));
}

function renderHistory() {
    const container = document.getElementById('history-list');
    if (!container) return;
    
    container.innerHTML = '';
    
    if (playHistory.length === 0) {
        container.innerHTML = '<div class="empty-state"><i class="fas fa-history"></i><p>Nenhum histórico</p></div>';
        return;
    }
    
    playHistory.forEach((track, index) => {
        const item = document.createElement('div');
        item.className = 'history-item';
        const date = new Date(track.playedAt);
        const timeAgo = getTimeAgo(track.playedAt);
        
        item.innerHTML = `
            <img src="${track.thumbnail}" alt="${track.title}">
            <div class="history-item-info">
                <div class="history-item-title">${track.title}</div>
                <div class="history-item-artist">${track.artist}</div>
                <div class="history-item-time">${timeAgo}</div>
            </div>
            <button class="history-item-play">
                <i class="fas fa-play"></i>
            </button>
        `;
        
        item.addEventListener('click', () => {
            addToPlaylist(track);
            playTrack(playlist.length - 1);
        });
        
        container.appendChild(item);
    });
}

function getTimeAgo(timestamp) {
    const seconds = Math.floor((Date.now() - timestamp) / 1000);
    
    if (seconds < 60) return 'Agora mesmo';
    if (seconds < 3600) return `${Math.floor(seconds / 60)} min atrás`;
    if (seconds < 86400) return `${Math.floor(seconds / 3600)} h atrás`;
    return `${Math.floor(seconds / 86400)} dias atrás`;
}

// Sistema de Notificações
function showNotification(message, type = 'info') {
    const notification = document.createElement('div');
    notification.className = `notification notification-${type}`;
    notification.innerHTML = `
        <i class="fas fa-${type === 'success' ? 'check-circle' : type === 'error' ? 'exclamation-circle' : 'info-circle'}"></i>
        <span>${message}</span>
    `;
    
    document.body.appendChild(notification);
    
    setTimeout(() => {
        notification.classList.add('show');
    }, 10);
    
    setTimeout(() => {
        notification.classList.remove('show');
        setTimeout(() => {
            notification.remove();
        }, 300);
    }, 3000);
}

// Sistema de Compartilhamento removido

// Sistema de Recomendações
async function getRecommendations() {
    if (playHistory.length === 0) return [];
    
    const lastTrack = playHistory[0];
    const artist = lastTrack.artist.split('-')[0].trim();
    
    try {
        const results = await post('searchMusic', { query: artist });
        return results.filter(r => r.videoId !== lastTrack.videoId).slice(0, 5);
    } catch (error) {
        return [];
    }
}

function renderRecommendations() {
    getRecommendations().then(recommendations => {
        const container = document.getElementById('recommendations');
        if (!container) return;
        
        container.innerHTML = '';
        
        if (recommendations.length === 0) {
            container.innerHTML = '<div class="empty-state"><i class="fas fa-magic"></i><p>Ouça músicas para receber recomendações</p></div>';
            return;
        }
        
        recommendations.forEach(track => {
            const item = document.createElement('div');
            item.className = 'recommendation-item';
            item.innerHTML = `
                <img src="${track.thumbnail}" alt="${track.title}">
                <div class="recommendation-info">
                    <div class="recommendation-title">${track.title}</div>
                    <div class="recommendation-artist">${track.artist}</div>
                </div>
                <button class="recommendation-play">
                    <i class="fas fa-play"></i>
                </button>
            `;
            
            item.addEventListener('click', () => {
                addToPlaylist(track);
                playTrack(playlist.length - 1);
            });
            
            container.appendChild(item);
        });
    });
}

// Equalizer Visual
function initVisualizer() {
    const canvas = document.getElementById('visualizer-canvas');
    if (!canvas) return;
    
    const ctx = canvas.getContext('2d');
    canvas.width = canvas.offsetWidth;
    canvas.height = canvas.offsetHeight;
    
    function drawVisualizer() {
        if (!visualizerActive || !isPlaying) return;
        
        ctx.clearRect(0, 0, canvas.width, canvas.height);
        
        const bars = 64;
        const barWidth = canvas.width / bars;
        
        for (let i = 0; i < bars; i++) {
            const height = Math.random() * canvas.height * 0.8;
            const x = i * barWidth;
            const y = canvas.height - height;
            
            const gradient = ctx.createLinearGradient(0, y, 0, canvas.height);
            gradient.addColorStop(0, '#1db954');
            gradient.addColorStop(1, '#1ed760');
            
            ctx.fillStyle = gradient;
            ctx.fillRect(x, y, barWidth - 2, height);
        }
        
        requestAnimationFrame(drawVisualizer);
    }
    
    drawVisualizer();
}

// Carregar dados salvos
function loadSavedData() {
    try {
        const savedPlaylistsData = localStorage.getItem('ShiroFy-playlists');
        if (savedPlaylistsData) {
            savedPlaylists = JSON.parse(savedPlaylistsData);
        }
        
        const historyData = localStorage.getItem('ShiroFy-history');
        if (historyData) {
            playHistory = JSON.parse(historyData);
        }
        
        const likedData = localStorage.getItem('ShiroFy-liked');
        if (likedData) {
            likedSongs = JSON.parse(likedData);
        }
    } catch (error) {
        console.error('Erro ao carregar dados:', error);
    }
}

// Salvar favoritos
function saveLikedSongs() {
    localStorage.setItem('ShiroFy-liked', JSON.stringify(likedSongs));
}

// Event Listeners Adicionais
const queueBtn = document.getElementById('queue-btn');

if (queueBtn) {
    queueBtn.addEventListener('click', () => {
        switchView(homeView);
        homeBtn.classList.add('active');
        document.querySelector('.queue-section').scrollIntoView({ behavior: 'smooth' });
    });
}

// Tabs da Biblioteca
const tabBtns = document.querySelectorAll('.library-tabs .tab-btn');
tabBtns.forEach(btn => {
    btn.addEventListener('click', () => {
        const tabName = btn.getAttribute('data-tab');
        
        // Remove active de todos
        tabBtns.forEach(b => b.classList.remove('active'));
        document.querySelectorAll('.tab-content').forEach(t => t.classList.remove('active'));
        
        // Ativa o selecionado
        btn.classList.add('active');
        document.getElementById(`tab-${tabName}`).classList.add('active');
        
        // Renderiza conteúdo
        if (tabName === 'saved') {
            renderSavedPlaylists();
        } else if (tabName === 'liked') {
            renderLikedSongs();
        } else if (tabName === 'history') {
            renderHistory();
        } else if (tabName === 'current') {
            renderPlaylist();
        }
    });
});

// Renderizar músicas favoritas
function renderLikedSongs() {
    const container = document.getElementById('liked-songs');
    if (!container) return;
    
    container.innerHTML = '';
    
    if (likedSongs.length === 0) {
        container.innerHTML = '<div class="empty-state"><i class="fas fa-heart"></i><p>Nenhuma música favorita</p><span>Curta músicas para vê-las aqui</span></div>';
        return;
    }
    
    likedSongs.forEach((track, index) => {
        const item = document.createElement('div');
        item.className = 'playlist-item';
        item.innerHTML = `
            <img src="${track.thumbnail}" alt="${track.title}">
            <div class="playlist-item-title">${track.title}</div>
            <div class="playlist-item-artist">${track.artist}</div>
        `;
        
        item.addEventListener('click', () => {
            addToPlaylist(track);
            playTrack(playlist.length - 1);
        });
        
        container.appendChild(item);
    });
}

// Limpar playlist
function clearPlaylist() {
    if (confirm('Limpar toda a playlist?')) {
        playlist = [];
        stopMusic();
        renderPlaylist();
        showNotification('Playlist limpa!', 'success');
    }
}

// Toggle visualizador
function toggleVisualizer() {
    visualizerActive = !visualizerActive;
    const btn = document.querySelector('.toggle-btn');
    btn.classList.toggle('active', visualizerActive);
    
    if (visualizerActive) {
        initVisualizer();
    }
}

// Adicionar botão de adicionar à fila nos resultados
function renderSearchResults() {
    searchResults.innerHTML = '';
    
    searchResultsData.forEach((track, index) => {
        const item = document.createElement('div');
        item.className = 'search-result-item';
        item.innerHTML = `
            <img src="${track.thumbnail}" alt="${track.title}" class="result-thumbnail">
            <div class="result-info">
                <div class="result-title">${track.title}</div>
                <div class="result-artist">${track.artist}</div>
            </div>
            <button class="add-to-playlist-btn" title="Adicionar à playlist">
                <i class="fas fa-plus"></i>
            </button>
        `;
        
        const addBtn = item.querySelector('.add-to-playlist-btn');
        
        // Menu de contexto
        item.addEventListener('contextmenu', (e) => {
            e.preventDefault();
            showContextMenu(e, track);
        });
        
        addBtn.addEventListener('click', (e) => {
            e.stopPropagation();
            addToPlaylist(track);
            addBtn.innerHTML = '<i class="fas fa-check"></i>';
            setTimeout(() => {
                addBtn.innerHTML = '<i class="fas fa-plus"></i>';
            }, 1000);
        });
        
        item.addEventListener('click', () => {
            addToPlaylist(track);
            playTrack(playlist.length - 1);
        });
        
        searchResults.appendChild(item);
    });
}

// Menu de contexto
function showContextMenu(event, track) {
    // Remove menu anterior se existir
    const oldMenu = document.querySelector('.context-menu');
    if (oldMenu) oldMenu.remove();
    
    const menu = document.createElement('div');
    menu.className = 'context-menu';
    menu.style.left = event.pageX + 'px';
    menu.style.top = event.pageY + 'px';
    
    menu.innerHTML = `
        <div class="context-menu-item" data-action="play">
            <i class="fas fa-play"></i> Tocar agora
        </div>
        <div class="context-menu-item" data-action="queue">
            <i class="fas fa-list"></i> Adicionar à fila
        </div>
        <div class="context-menu-item" data-action="playlist">
            <i class="fas fa-plus"></i> Adicionar à playlist
        </div>
    `;
    
    document.body.appendChild(menu);
    
    menu.querySelectorAll('.context-menu-item').forEach(item => {
        item.addEventListener('click', () => {
            const action = item.getAttribute('data-action');
            
            switch(action) {
                case 'play':
                    addToPlaylist(track);
                    playTrack(playlist.length - 1);
                    break;
                case 'queue':
                    addToQueue(track);
                    break;
                case 'playlist':
                    addToPlaylist(track);
                    showNotification('Adicionado à playlist', 'success');
                    break;
            }
            
            menu.remove();
        });
    });
    
    // Remove ao clicar fora
    setTimeout(() => {
        document.addEventListener('click', () => menu.remove(), { once: true });
    }, 10);
}

// Atalhos de teclado
document.addEventListener('keydown', (e) => {
    if (container.style.display === 'none') return;
    
    // ESC = Fechar
    if (e.code === 'Escape') {
        e.preventDefault();
        container.style.display = 'none';
        post('closeSpotify').catch(err => console.log('Erro ao fechar:', err));
        return;
    }
    
    // Espaço = Play/Pause
    if (e.code === 'Space' && e.target.tagName !== 'INPUT') {
        e.preventDefault();
        togglePlayPause();
    }
    
    // Seta direita = Próxima
    if (e.code === 'ArrowRight' && e.ctrlKey) {
        e.preventDefault();
        nextTrack();
    }
    
    // Seta esquerda = Anterior
    if (e.code === 'ArrowLeft' && e.ctrlKey) {
        e.preventDefault();
        prevTrack();
    }
    
    // L = Curtir
    if (e.code === 'KeyL' && e.ctrlKey) {
        e.preventDefault();
        likeBtn.click();
    }
    
    // S = Shuffle
    if (e.code === 'KeyS' && e.ctrlKey) {
        e.preventDefault();
        shuffleBtn.click();
    }
});

// Inicialização
loadSavedData();
renderSavedPlaylists();
renderRecommendations();

// Torna funções globais
window.onYouTubeIframeAPIReady = onYouTubeIframeAPIReady;
window.savePlaylist = savePlaylist;
window.clearPlaylist = clearPlaylist;
window.toggleVisualizer = toggleVisualizer;
