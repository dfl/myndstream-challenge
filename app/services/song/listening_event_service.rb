class Song::ListeningEventService
  def self.track_progress(user:, song:, progress: )
    raise ArgumentError, "User must be provided" if user.blank?
    raise ArgumentError, "Song must be provided" if song.blank?
    raise ArgumentError, "Progress must be provided" if progress.blank?
    event_
    name = case progress.to_i
            when 25 then "song_progress_25"
            when 50 then "song_progress_50"
            when 75 then "song_progress_75"
            when 100 then "song_completed"
            else return # Ignore other percentages
            end
    
    existing_event = Ahoy::Event.where(user_id:, name:, properties: { song: }).first
    return if existing_event.present? # Avoid duplicates

    Ahoy.track(event_name, { song_id: song.id, progress: progress_percentage })
  end
end