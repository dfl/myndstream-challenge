class Api::BaseController < ApplicationController #ActionController::API
  before_action :authenticate_user!

  skip_before_action :track_ahoy_visit
  before_action :set_default_format
  
  protected

  def authenticate_user!
    unless Current.session      
      render json: { error: 'Unauthorized' }, status: :unauthorized
    end
    ahoy.authenticate(Current.user)
  end

  protected

  def set_default_format
    request.format = :json
  end

  # Ahoy Event tracking
  def ahoy
    @ahoy ||= Ahoy::Tracker.new(controller: self, api: true)
  end

end
