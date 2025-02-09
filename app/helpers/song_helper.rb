module SongHelper
  def song_display(song)
    "#{song.title || "Unknown Title"} - #{song.artist || "Unknown Artist"}"
  end
end
