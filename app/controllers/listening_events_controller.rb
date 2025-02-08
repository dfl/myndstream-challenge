class ListeningEventsController < ApplicationController
  # before_action :authenticate_user!

  def track
    song = Song.find(params[:song_id])
    progress = params[:progress].to_i

    SongListeningTracker.track_progress(current_user, song, progress)

    render json: { message: "Listening event recorded" }, status: :ok
  end
end