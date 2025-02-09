class Api::BaseController < ApplicationController #ActionController::API
  before_action :authenticate_user!

  skip_before_action :track_ahoy_visit
  # before_action :check_ahoy_params
  before_action :set_default_format
  
  protected

  # def set_current_user
  #   Current.session = session
  #   user = User.find_by(id: session[:user_id])
  #   puts "Current.session: #{Current.session}"
  # end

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

  def check_ahoy_params
    if ahoy.send(:missing_params?)
      logger.info "[ahoy] Missing required parameters"
      render plain: "Missing required parameters\n", status: :bad_request
    end
  end

end
