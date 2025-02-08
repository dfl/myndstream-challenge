class SongsController < ApplicationController
  require 'mime/types'

  def index
    @songs = Song.includes(:listening_events).all
  end


  def audio_file
    @song = Song.find(params[:id])
    path = @song.filepath
    if File.exist?(path)
      send_file path, type: mime_type_from_extension(path), disposition: 'inline'
    else
      Rails.logger.error{ "File not found: #{path}" }
      render json: { error: "File not found" }, status: :not_found
    end
  end

  private

  def mime_type_from_extension(file_path)
    MIME::Types.type_for(file_path).first&.content_type || 'application/octet-stream'
  end

end
