class API::SongEventsController < API::BaseController

  def track_playback
    song = Song.find(params[:song_id])
    percent = params[:percent].to_i
    Song::EventService.track_progress(song:, percent:, user: current_user, controller: self)

    render json: { message: "Listening event recorded" }, status: :ok
  end
end