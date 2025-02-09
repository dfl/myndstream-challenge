require "test_helper"

class Api::V1::SongsEventsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @song = songs(:one)
    @params = { song_event: { song_id: @song.id, percent: 50 } }
  end

  context "no authentication" do
    context "XHR POST :track_playback" do
      setup do
        post track_playback_api_v1_song_events_path,
              params: @params, xhr: true
      end
      should "refuse request" do
        assert_response :unauthorized
      end
    end
  end

  context "authenticated user" do
    setup do
      @user = users(:one)
      sign_in @user
    end

    context "XHR POST :track_playback" do
      setup do
        @action = -> { post track_playback_api_v1_song_events_path,
                            params: @params, xhr: true }
      end
      should "record event" do
        assert_difference ->{@song.listening_events.count}, 1 do
          @action.call
        end
        assert_response :success
        assert_equal JSON.parse(@response.body)["message"], "Listening event recorded"
      end
    end

  end
end