class Api::V1::SongEventsController < Api::BaseController

  def track_playback
    song = Song.find(track_params[:song_id])
    percent = track_params[:percent].to_i
    if percent.between?(0, 100) # extra validation
      Rails.logger.debug{ "making a call to Song::EventService" }
      Song::EventService.new(ahoy:, user: Current.user)
                        .track_progress(song:,percent:)
      render json: { message: "Listening event recorded" }, status: :ok
    else
      render json: { error: "Invalid percentage value" }, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Song not found" }, status: :not_found
  end

  private

  def track_params
    params.require(:song_event).permit(:song_id, :percent)
  end

end