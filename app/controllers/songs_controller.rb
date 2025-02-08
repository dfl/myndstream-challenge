class SongsController < ApplicationController
  require 'mime/types'

  def index
    @songs = Song.includes(:listening_events).all
  end


  def show
    song = Song.find(params[:id])
    file_path = song.filepath
  
    unless File.exist?(file_path)
      Rails.logger.error { "File not found: #{file_path}" }
      return render json: { error: "File not found" }, status: :not_found
    end
  
    # Open the file for streaming via Rack
    file = File.open(file_path, "rb")
  
    # Use Rack's streaming response
    response.headers["Content-Type"] = mime_type_from_extension(file_path)
    response.headers["Content-Disposition"] = "inline"
    response.headers["Cache-Control"] = "no-cache"
    response.headers["Transfer-Encoding"] = "chunked"
  
    # Close the connection after streaming
    self.response_body = Enumerator.new do |yielder|
      begin
        while chunk = file.read(8192)  # Read in 8KB chunks
          yielder << chunk
        end
      ensure
        file.close
      end
    end
  end
  
  
  private
  
  def mime_type_from_extension(file_path)
    MIME::Types.type_for(file_path).first&.content_type || 'application/octet-stream'
  end

end
