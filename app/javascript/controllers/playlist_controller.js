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
    this.constructor.csrfToken = document.querySelector('meta[name="csrf-token"]').content;
    this.playButtonTarget.textContent = this.playIconValue;
    this.constructor.durationTarget = document.getElementById('duration');
    this.constructor.songDisplay = document.getElementById('song-display');

    this.songs = this.getSongs();
    this.currentIndex = 0;
    this.sound = null;
    this.isPlaying = false;
    this.lastTrackedPercentage = -1;

    if (this.songs.length > 0) {
      this.setupPlayButton();
    }
  }

  getSongs() {
    return Array.from(this.element.querySelectorAll("[data-audio-src]")).map((el) => ({
      url: el.dataset.audioSrc,
      format: el.dataset.audioFormat,
      display: el.dataset.songDisplay
    }));
  }

  setupPlayButton() {
    this.playButtonTarget.addEventListener("click", () => this.togglePlay());
  }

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

  playSong(index) {
    if (this.songs.length === 0) return;

    if (this.sound) {
      this.sound.unload();
    }

    const song = this.songs[index];
    this.currentSongId = song.url.match(/\/songs\/(\d+)/)[1];
    this.constructor.songDisplay.textContent = song.display;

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
        const nextIndex = (index + 1) % this.songs.length;
        this.playSong(nextIndex);
      }
    });

    this.sound.play();
    this.startTracking();
  }

  updateButton() {
    this.playButtonTarget.textContent = this.isPlaying ? this.pauseIconValue : this.playIconValue;
  }

  startTracking() {
    this.constructor.trackingInterval = setInterval(() => {
      if (!this.sound) return;
      const currentTime = this.sound.seek();
      const duration = this.sound.duration();
      const percentage = Math.round((currentTime / duration) * 100);

      this.updateDuration(Math.round(currentTime));
      this.updatePlaybackProgress(percentage);

      const milestone = Math.floor(percentage / 25) * 25;
      if (milestone !== this.lastTrackedPercentage && percentage >= milestone) {
        this.trackPlayback(milestone);
        this.lastTrackedPercentage = milestone;
      }
    }, 200);
  }

  stopTracking(resetDuration = true) {
    if (this.constructor.trackingInterval) {
      clearInterval(this.constructor.trackingInterval);
      if (resetDuration) this.updateDuration(0);
    }
  }

  updatePlaybackProgress(percentage) {
    const percentRange = document.getElementById("percent");
    if (percentRange) {
      percentRange.value = percentage;
    }
  }

  updateDuration(seconds) {
    if (this.constructor.durationTarget) {
      this.constructor.durationTarget.textContent = this.formatDuration(seconds);
    }
  }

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
