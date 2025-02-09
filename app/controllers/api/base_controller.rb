class Api::BaseController < ApplicationController #ActionController::API
  skip_before_action :track_ahoy_visit
  before_action :set_default_format
  before_action :authenticate_ahoy

  protected

  # overload Authentication concern inherited from ApplicationController
  def request_authentication 
    render json: { error: 'Unauthorized' }, status: :unauthorized
  end

  protected

  def set_default_format
    request.format = :json
  end

  # Ahoy Event tracking
  def ahoy
    @ahoy ||= Ahoy::Tracker.new(controller: self, api: true)
  end

  def authenticate_ahoy
    ahoy.authenticate(Current.user)
  end


end
