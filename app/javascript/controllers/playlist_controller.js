import { Controller } from "@hotwired/stimulus";
import { Howl } from "howler";

export default class extends Controller {
  // static targets = ["playButton", "duration", "songDisplay"];

  // Autoplay code from https://github.com/goldfire/howler.js/issues/191
  connect() {
    this.songs = this.getSongs();
    this.currentIndex = 0;
    if (this.songs.length > 0) {
      this.autoplay(this.currentIndex);
    }
  }

  getSongs() {
    return Array.from(this.element.querySelectorAll("[data-audio-src]"))
      .map((el) => el.dataset.audioSrc);
  }

  autoplay(index) {
    if (this.songs.length === 0) return;
    console.log("autoplay", this.songs[index]);
    this.sound = new Howl({
      src: [this.songs[index]],
      format: ["mp3"],
      preload: true,
      html5: true,
      onend: () => {
        const nextIndex = (index + 1) % this.songs.length;
        this.autoplay(nextIndex);
      }
    });
    // console.log(this.sound);
    this.sound.play();
  }
}
