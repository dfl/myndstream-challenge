class Components::Song < Components::Base
  def initialize(song)
    @song = song
  end

  def view_template(&)
    div(class: "song") do 
      title do 
        title_with_duration
      end
    end
  end

  def title(&) 
    div(class: "song-title", &)
  end

  private

  def format_duration(seconds)
    hours, remainder = (seconds || 0).divmod(3600)
    minutes, seconds = remainder.divmod(60)
    
    if hours > 0
      Kernel.format("%02d:%02d:%02d", hours, minutes, seconds)
    else
      Kernel.format("%02d:%02d", minutes, seconds)
    end
  end

  def title_with_duration
    "#{@song.title || "Unknown Title"} - #{@song.artist || "Unknown Artist"} (#{format_duration(@song.duration)})"
  end
end
