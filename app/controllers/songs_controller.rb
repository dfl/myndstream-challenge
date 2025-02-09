class SongsController < ApplicationController

  require 'mime/types'

  def index
    @songs = Song.includes(:listening_events).all
  end


  def show
    # head :unauthorized and return unless request.xhr?

    song = Song.find(params[:id])
    file_path = song.file_path_on_disk
      
    unless File.exist?(file_path)
      Rails.logger.error("File not found: #{file_path}")
      return render json: { error: "File not found" }, status: :not_found
    end
  
    send_file file_path,
              type: mime_type_from_extension(song.filename),
              disposition: "inline",
              stream: true,
              buffer_size: 8192
  end
  
  
  
  private
  
  def mime_type_from_extension(file_path)
    MIME::Types.type_for(file_path).first&.content_type || 'application/octet-stream'
  end

end
