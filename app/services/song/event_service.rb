class Song::EventService
  attr_reader :user, :song, :percent, :event_name

  def initialize(ahoy:, user:)
    raise ArgumentError, "Ahoy object must be provided" if ahoy.blank?
    raise ArgumentError, "User must be provided" if user.blank?
    @ahoy = ahoy
    @user = user
  end

  def track_progress(song:, percent:0)
    raise ArgumentError, "Song must be provided" if song.blank?
    @song    = song
    @percent = percent
    @event_name = case percent
                  when 0, nil
                    "song_started"
                  when 25, 50, 75, 100
                    "song_progress_#{percent}"
                  end
    return unless @event_name # Ignore other percentages

    log_error("duplicate event debounced") && return if recent_duplicate?    
    log_error("event out of order")        && return if out_of_order?

    @ahoy.track event_name, attributes
  end

  private

  def attributes
    { song_id: song.id, user_id: user.id }
  end

  def recent_duplicate?
    remaining_time = song.duration * (100 - percent.to_f) / 100
    debounce_limit = Time.current - 5.seconds #remaining_time.seconds # this might be too wide?
    Ahoy::Event.where(user:, song:, name: event_name)
               .where("time >= ?", debounce_limit)
               .exists?.tap do |result|
        Rails.logger.error { "Checking for recent duplicate event: #{result}" }
    end

  end

  def out_of_order?
    if prior_event = Ahoy::Event.where(user:, song:)
                                .where("name LIKE ?", "song_progress_%")
                                .order(time: :desc)
                                .pick(:name)
      if prior_percent = prior_event.match(/\d+$/)[0].to_i
        return percent < prior_percent
      end
    end
  end

  def log_error msg
    Rails.logger.error { "#{msg}: #{attributes.merge(event_name:)}" }
  end

end
