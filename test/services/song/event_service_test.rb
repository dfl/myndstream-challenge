require 'test_helper'

class Song::EventServiceTest < ActiveSupport::TestCase
  include ActiveSupport::Testing::TimeHelpers

  context "#new" do
    should "raise error if ahoy is missing" do
      assert_raises ArgumentError, "Ahoy must be provided" do
        Song::EventService.new(ahoy: nil, user: users(:one))
      end
    end
    should "raise error if user is missing" do
      assert_raises ArgumentError, "User must be provided" do
        Song::EventService.new(ahoy: Ahoy::Tracker.new, user: nil)
      end
    end
  end

  context "given a service object" do
    setup do
      @user = users(:one)
      Current.stubs(:user).returns(@user)
      @service = Song::EventService.new(ahoy: Ahoy::Tracker.new, user: @user)
      # Ahoy::Event.destroy_all # Clear existing events
    end
    context "and a song" do
      setup do
        @song = songs(:one)
      end

      context "#track_progress" do
        context "error checking" do

          should "raise exception if song is missing" do
            assert_raises ArgumentError, "Song must be provided" do
              @service.track_progress(song: nil)
            end
          end

          should "ignore invalid percentage values" do
            assert_no_difference ->{ Ahoy::Event.count } do
              @service.track_progress(song: @song, percent: 10) # Not 25, 50, 75, 100
            end
          end

          should "default to 0 if percent is missing" do
            assert_difference ->{ @song.events.where(name:"song_started").count }, 1 do
              @service.track_progress(song: @song, percent: nil)
            end
          end

        end

        should "track an event if no duplicate exists" do
          assert_difference ->{ @song.events.where(name:"song_progress_50").count }, 1 do
            @service.track_progress(song: @song, percent: 50)
          end

          event = @song.events.last
          assert_equal "song_progress_50", event.name
          assert_equal @song.id, event.song_id
          # FIXME unclear why event.user_id is nil
          assert_equal @user.id, event.user_id 
        end

        context "with a closely-timed extant event" do
          setup do
            @service.track_progress(song: @song)
          end
          should "not create a duplicate due to debouncing" do
            assert_no_difference ->{@song.events.count} do
              @service.track_progress(song: @song)
            end
          end

          should "allow a new event after debounce period has ended" do
            travel_to Time.current do
              @service.track_progress(song: @song, percent: 50)
            end
      
            travel 6.seconds
            assert_difference ->{@song.events.count}, 1 do
              @service.track_progress(song: @song, percent: 50)
            end

          end
        end
      end
    end
  end

end