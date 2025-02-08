require 'test_helper'

class Song::EventServiceTest < ActiveSupport::TestCase
  include ActiveSupport::Testing::TimeHelpers

  context "intializer" do
    should "raise error if ahoy is missing" do
      assert_raises ArgumentError, "Ahoy must be provided" do
        Song::EventService.new(ahoy: nil, user: users(:admin))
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
      @user = users(:admin)
      @song = songs(:one)
      @service = Song::EventService.new(ahoy: Ahoy::Tracker.new, user: @user)
      # Ahoy::Event.destroy_all # Clear existing events
    end

    context "#track_progress" do
      context "when invalid input is given" do

        should "raise error if song is missing" do
          assert_raises ArgumentError, "Song must be provided" do
            @service.track_progress(song: nil)
          end
        end

        should "default to 0 if percent is missing" do
          assert_difference 'Ahoy::Event.where(name:"song_started").count', 1 do
            @service.track_progress(song: @song, percent: nil)
          end
        end

        should "ignore invalid percentage values" do
          assert_no_difference 'Ahoy::Event.count' do
            @service.track_progress(song: @song, percent: 10) # Not 25, 50, 75, 100
          end
        end
      end

      should "track an event if no duplicate exists" do
        assert_difference 'Ahoy::Event.count', 1 do
          @service.track_progress(song: @song, percent: 50)
        end

        event = Ahoy::Event.last
        assert_equal "song_progress_50", event.name
        assert_equal @user.id, event.properties["user_id"]
        assert_equal @song.id, event.properties["song_id"]
      end

      context "given an extant event" do
        setup do
          @service.track_progress(song: @song)
        end
        should "not create a duplicate event" do
          Ahoy::Event.any_instance.expects(:save!).never
          @service.track_progress(song: @song)
        end

        should "allow a new event after the song has ended" do
          travel_to Time.current do
            @service.track_progress(song: @song, percent: 50)
          end
    
          travel 201.seconds # Move beyond song.duration window
          Ahoy::Event.any_instance.expects(:save!).once  
          # assert_difference 'Ahoy::Event.count', 1 do
            @service.track_progress(song: @song, percent: 50)
          # end

        end
      end

    end
  end

end