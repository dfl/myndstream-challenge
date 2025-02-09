require "test_helper"

class EventsControllerTest < ActionDispatch::IntegrationTest
  context "no user logged in" do
    context "GET :index" do
      setup do
        get events_path
      end
      should "redirect to login" do
        assert_redirected_to new_session_path
      end
    end
  end

  context "user logged in" do
    setup do
      @user = users(:one)
      sign_in @user
    end

    context "GET :index" do
      setup do
        get events_path
      end

      should "responde with :success" do
        assert_response :success
      end
    end

  end
end
