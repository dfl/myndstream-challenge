class SongsController < ApplicationController

  def index
    @songs = Song.includes(:listening_events).all
  end

end
