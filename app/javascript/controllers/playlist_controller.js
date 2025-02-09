import { Controller } from "@hotwired/stimulus";
import { Howl } from "howler";

export default class extends Controller {
  static targets = ["playButton", "duration", "songDisplay"];
  static values = {
    playIcon: { type: String, default: "▶️" },
    pauseIcon: { type: String, default: "⏸️" },
    rewindIcon: { type: String, default: "⏪" },
  }

  connect() {
    // Grab CSRF token for making requests
    this.constructor.csrfToken = document.querySelector('meta[name="csrf-token"]').content;
    
    // Initialize UI elements
    this.playButtonTarget.textContent = this.playIconValue;
    this.constructor.durationTarget = document.getElementById('duration');
    this.constructor.songDisplay = document.getElementById('song-display');

    // Load song list
    this.songs = this.getSongs();
    this.currentIndex = 0;
    this.sound = null;
    this.isPlaying = false;
    this.lastTrackedPercentage = -1;

    // If there are songs available, setup the play button
    if (this.songs.length > 0) {
      this.setupPlayButton();
    }
  }

  // Extracts audio files from the DOM
  getSongs() {
    return Array.from(this.element.querySelectorAll("[data-audio-src]")).map((el) => ({
      url: el.dataset.audioSrc,
      format: el.dataset.audioFormat,
      display: el.dataset.songDisplay
    }));
  }

  // Binds the play button click event
  setupPlayButton() {
    this.playButtonTarget.addEventListener("click", () => this.togglePlay());
  }

  // Toggles between playing and pausing the song
  togglePlay() {
    if (!this.sound) {
      this.playSong(this.currentIndex);
      this.isPlaying = true;
      this.updateButton();
    } else if (this.sound.playing()) {
      this.sound.pause();
      this.isPlaying = false;
      this.updateButton();
    } else {
      this.sound.play();
      this.isPlaying = true;
      this.updateButton();
    }
  }

  // Plays a song by index
  playSong(index) {
    if (this.songs.length === 0) return;

    // Unload the current sound instance if it exists
    if (this.sound) {
      this.sound.unload();
    }

    const song = this.songs[index];
    this.currentSongId = song.url.match(/\/songs\/(\d+)/)[1]; // Extracts song ID from URL
    this.constructor.songDisplay.textContent = song.display;

    // Initialize Howler.js sound instance
    this.sound = new Howl({
      src: [song.url],
      format: [song.format],
      preload: true,
      html5: true,
      onplayerror: () => {
        this.sound.once('unlock', () => {
          this.sound.play();
        });
      },
      onend: () => {
        // Play next song in playlist, looping if necessary
        const nextIndex = (index + 1) % this.songs.length;
        this.playSong(nextIndex);
      }
    });

    this.sound.play();
    this.startTracking();
  }

  // Updates the Play/Pause button icon
  updateButton() {
    this.playButtonTarget.textContent = this.isPlaying ? this.pauseIconValue : this.playIconValue;
  }

  // Starts interval-based tracking of playback time
  startTracking() {
    this.constructor.trackingInterval = setInterval(() => {
      if (!this.sound) return;

      const currentTime = this.sound.seek();
      const duration = this.sound.duration();
      const percentage = Math.round((currentTime / duration) * 100);

      this.updateDuration(Math.round(currentTime));
      this.updatePlaybackProgress(percentage);

      // Track position at 25% increments
      const milestone = Math.floor(percentage / 25) * 25;
      if (milestone !== this.lastTrackedPercentage && percentage >= milestone) {
        this.trackPlayback(milestone);
        this.lastTrackedPercentage = milestone;
      }
    }, 200);
  }

  // Stops tracking playback (e.g., when the song ends)
  stopTracking(resetDuration = true) {
    if (this.constructor.trackingInterval) {
      clearInterval(this.constructor.trackingInterval);
      if (resetDuration) this.updateDuration(0);
    }
  }

  // Updates the playback progress bar
  updatePlaybackProgress(percentage) {
    const percentRange = document.getElementById("percent");
    if (percentRange) {
      percentRange.value = percentage;
    }
  }

  // Updates the displayed playback duration
  updateDuration(seconds) {
    if (this.constructor.durationTarget) {
      this.constructor.durationTarget.textContent = this.formatDuration(seconds);
    }
  }

  // Sends playback progress updates to the server
  trackPlayback(percentage) {
    console.log('Tracking Playback Event:', percentage);
    fetch('/api/v1/song_events/track_playback', {
      method: 'POST',
      credentials: 'same-origin',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': this.constructor.csrfToken
      },
      body: JSON.stringify({
        song_event: {
          song_id: this.currentSongId,
          percent: percentage
        }
      })
    }).catch(error => console.error('Error tracking playback:', error));
  }

  // Converts seconds into HH:MM:SS or MM:SS format
  formatDuration(seconds) {
    if (!seconds && seconds !== 0) return '00:00';

    const hours = Math.floor(seconds / 3600);
    const remainder = seconds % 3600;
    const minutes = Math.floor(remainder / 60);
    const secs = remainder % 60;

    if (hours > 0) {
      return `${String(hours).padStart(2, '0')}:${String(minutes).padStart(2, '0')}:${String(secs).padStart(2, '0')}`;
    } else {
      return `${String(minutes).padStart(2, '0')}:${String(secs).padStart(2, '0')}`;
    }
  }
}
