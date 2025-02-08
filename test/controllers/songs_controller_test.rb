require "test_helper"

class SongsControllerTest < ActionDispatch::IntegrationTest
  context "GET :index" do
    setup do
      get songs_path
    end

    should "responde with :success" do
      assert_response :success
    end
  end

end
