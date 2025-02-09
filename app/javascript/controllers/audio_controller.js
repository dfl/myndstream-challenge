import { Controller } from "@hotwired/stimulus";
import { Howl } from "howler";

export default class extends Controller {
  static targets = ["playButton"];
  static values = {
    playIcon: { type: String, default: "▶️" },
    pauseIcon: { type: String, default: "⏸️" },
    rewindIcon: { type: String, default: "⏪" }
  }

  connect() {
    this.playButtonTarget.textContent = this.playIconValue;
    this.sound = new Howl({
      src: [this.element.dataset.audioSrc],
      html5: true,
    });

    this.sound.on("play", () => {
      this.updateButtonText();
    });

    this.sound.on("pause", () => {
      this.updateButtonText();
    });

    this.sound.on("end", () => {
      this.playButtonTarget.textContent = this.playIconValue;
    });
  }

  play() {
    if (this.sound.playing()) {
      this.sound.pause();
    } else {
      this.sound.play();
    }
  }

  rewind() {
    this.sound.seek(0);
  }

  updateButtonText() {
    requestAnimationFrame(() => {
      this.playButtonTarget.textContent = this.sound.playing() ? this.pauseIconValue : this.playIconValue;
    });
  }
}
