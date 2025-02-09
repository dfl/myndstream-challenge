class Api::V1::SongEventsController < Api::V1::BaseController

  def track_playback
    song = Song.find(track_params[:song_id])
    percent = params[:percent].to_i
    if percent.between?(0, 100) # extra validation
      Song::EventService.track_progress(
        song:,
        percent:,
        user: current_user,
        controller: self
      )
      render json: { message: "Listening event recorded" }, status: :ok
    else
      render json: { error: "Invalid percentage value" }, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Song not found" }, status: :not_found
  end

  private

  def track_params
    params.require(:event).permit(:song_id, :percentage)
  end

end