class Api::V1::BaseController < ActionController::API

  skip_before_action :track_ahoy_visit
  before_action :authenticate_user!
  before_action :set_default_format
  before_action :check_params

  protected

  def set_default_format
    request.format = :json
  end


  # Ahoy Event tracking
  def ahoy
    @ahoy ||= Ahoy::Tracker.new(controller: self, api: true)
  end

  def authenticate_user!
    # TODO: implement authentication based on token
    current_user = User.find( params[:user_id] )
    ahoy.authenticate(current_user)
  end

  def check_params
    if ahoy.send(:missing_params?)
      logger.info "[ahoy] Missing required parameters"
      render plain: "Missing required parameters\n", status: :bad_request
    end
  end

end
