class EventsController < ApplicationController
  def index
    @events = Ahoy::Event.all
  end
end
