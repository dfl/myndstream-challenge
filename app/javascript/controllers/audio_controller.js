import { Controller } from "@hotwired/stimulus";
import { Howl } from "howler";

export default class extends Controller {
  static targets = ["playButton", "duration", "songDisplay"];
  static values = {
    playIcon: { type: String, default: "▶️" },
    pauseIcon: { type: String, default: "⏸️" },
    rewindIcon: { type: String, default: "⏪" },
  }
  static currentlyPlaying = null;
  static durationTarget = null;
  static trackingInterval = null;

  connect() {
    this.playButtonTarget.textContent = this.playIconValue;
    this.constructor.durationTarget = document.getElementById('duration');
    this.constructor.songDisplay = document.getElementById('song-display');

    const audioSrc = this.element.dataset.audioSrc;
    this.songId = audioSrc.match(/\/songs\/(\d+)/)[1];
    this.sound = new Howl({
      src: [this.element.dataset.audioSrc],
      format: [this.element.dataset.audioFormat],
      html5: true,
    });

    this.lastTrackedPercentage = -1;

    this.sound.on("play", () => {
      if (this.isOtherSongPlaying()) {
        this.constructor.currentlyPlaying.stop();
      }
      this.setAsCurrentlyPlaying();
      this.updateButtonText();
      this.startTracking();
    });

    this.sound.on("pause", () => {
      if (this.constructor.currentlyPlaying === this) {
        this.constructor.currentlyPlaying = null;
      }
      this.updateButtonText();
      this.stopTracking(false); // don't reset duration
    });

    this.sound.on("end", () => {
      if (this.constructor.currentlyPlaying === this) {
        this.constructor.currentlyPlaying = null;
      }
      this.playButtonTarget.textContent = this.playIconValue;
      this.stopTracking();
    });
  }

  disconnect() {
    this.stopTracking();
    this.clearCurrentlyPlaying();
    this.sound.unload();
  }

  play() {
    if (this.sound.playing()) {
      this.sound.pause();
    } else {
      this.sound.play();
    }
  }

  stop() {
    this.sound.stop();
    this.lastTrackedPercentage = 0;
    this.stopTracking();
    this.updateButtonText();
  }

  rewind() {
    this.sound.seek(0);
  }

  isOtherSongPlaying() {
    return this.constructor.currentlyPlaying && this.constructor.currentlyPlaying !== this;
  }

  setAsCurrentlyPlaying() {
    this.constructor.currentlyPlaying = this;
  }

  clearCurrentlyPlaying() {
    if (this.constructor.currentlyPlaying === this) {
      this.constructor.currentlyPlaying = null;
    }
  }

  updateButtonText() {
    requestAnimationFrame(() => {
      this.playButtonTarget.textContent = this.sound.playing() ? this.pauseIconValue : this.playIconValue;
    });
  }

  updatePlaybackProgress(percentage) {
    const percentRange = document.getElementById("percent");
    if (percentRange) {
      percentRange.value = percentage;
    }
  }

  startTracking() {
    this.progressInterval = setInterval(() => {
      const currentTime = this.sound.seek();
      const duration = this.sound.duration();
      const percentage = Math.floor((currentTime / duration) * 100);
      console.debug(`Progress: ${percentage}%`);
      const milestone = Math.floor(percentage / 25) * 25;
      if (milestone !== this.lastTrackedPercentage && percentage >= milestone) {
        this.trackPlayback(milestone);
        this.lastTrackedPercentage = milestone;
      }
    }, 1000);
  }

  updateDuration(seconds) {
    if (this.constructor.durationTarget) {
      this.constructor.durationTarget.textContent = this.formatDuration(seconds);
    }
  }

  startTracking() {
    this.constructor.songDisplay.textContent = this.element.dataset.songDisplay;

    this.constructor.trackingInterval = setInterval(() => {
      const currentTime = this.sound.seek();
      const duration = this.sound.duration();
      const percentage = Math.floor((currentTime / duration) * 100);

      this.updateDuration(Math.round(currentTime));
      this.updatePlaybackProgress(percentage); // Update the range input

      // Track progress milestones
      const milestone = Math.floor(percentage / 25) * 25;
      if (milestone !== this.lastTrackedPercentage && percentage >= milestone) {
        this.trackPlayback(milestone);
        this.lastTrackedPercentage = milestone;
      }
    }, 100);
  }

  stopTracking(resetDuration = true) {
    if (this.constructor.trackingInterval) {
      clearInterval(this.constructor.trackingInterval);
      if (resetDuration)
        this.updateDuration(0);
    }
  }

  trackPlayback(percentage) {
    console.log('Tracking Playback Event:', percentage);
    fetch('/api/v1/song_events/track_playback', {
      method: 'POST',
      credentials: 'same-origin',
      headers: {
        'Content-Type': 'application/json',
        // TODO cache the CSRF token
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content,
        // 'Accept': 'application/json'
      },
      body: JSON.stringify({
        song_event: {
          song_id: this.songId,
          percent: percentage
        }
      })
    })
      .catch(error => console.error('Error tracking playback:', error));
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

