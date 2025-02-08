import { Controller } from "@hotwired/stimulus";
import { Howl } from "howler";

export default class extends Controller {
  static targets = ["playButton"];

  connect() {
    this.sound = new Howl({
      src: [this.element.dataset.src],
      html5: true,
      // xhr: {
      //   headers: {
      //     Authorization: 'Bearer:' + token,
      //   },
      //   withCredentials: true,
      // }
    });


    this.sound.on("load", () => {
      console.log("Audio loaded:", this.sound._state); // Should log "loaded"
    });

    this.sound.on("end", () => {
      this.playButtonTarget.textContent = "Play";
    });

    console.log("Sound state at connection:", this.sound.state());
  }


  play() {
    console.log("Play button clicked");
    console.log("Current sound:", this.sound);
    console.log("Is playing?", this.sound.playing());

    if (this.sound.playing()) {
      this.sound.pause();
    } else {
      this.sound.play();
    }
    this.updateButtonText();
  }

  updateButtonText() {
    this.playButtonTarget.textContent = this.sound.playing() ? "Pause" : "Play";
  }
}
