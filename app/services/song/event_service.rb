class Song::EventService
  attr_reader :user

  def initialize(ahoy:, user:)
    raise ArgumentError, "Ahoy object must be provided" if ahoy.blank?
    raise ArgumentError, "User must be provided" if user.blank?
    @ahoy = ahoy
    @user = user
  end

  def track_progress(song:, percent:0)
    raise ArgumentError, "Song must be provided" if song.blank?

    case percent.to_i
    when 0
      name = "song_started"
    when 25, 50, 75, 100
      name = "song_progress_#{percent}"
    else
      return # Ignore other percentages
    end

    return if recent_duplicate?(name:, song:, percent:)
    return if not_monotonic?(song:, percent:)

    @ahoy.track name, { song_id: song.id, user_id: user.id }
  end

  private

  def recent_duplicate?(name:, song:, percent:)
    puts "********** Checking for recent duplicate: #{name} - #{song.id}"
    debounce_limit = Time.current - (song.duration * percent.to_f / 100).seconds

    # puts "debounce_limit: #{debounce_limit} Now: #{Time.current}"
    
    Ahoy::Event.where(user:, name:, song:)
              #  .where("time >= ?", debounce_limit)
               .exists?
  end

  def not_monotonic?(song:, percent:)
    last_progress = Ahoy::Event.where(user:, song:)
                               .where("name LIKE ?", "song_progress_%")
                               .order(time: :desc)
                               .limit(1)
                               .pluck(:name) # Gets only the event name

    last_percent = last_progress.first&.match(/\d+$/)&.to_s.to_i
    last_percent && percent.to_i < last_percent
  end
end
