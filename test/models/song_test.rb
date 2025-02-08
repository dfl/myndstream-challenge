require "test_helper"

class SongTest < ActiveSupport::TestCase
  should validate_presence_of(:filepath)
  should have_many(:listening_events)

  context "on create" do
    setup do
      filepath = File.expand_path("../fixtures/files/test.mp3", __dir__)
      @song = Song.new(filepath:)
      @song.save
    end

    should "fetch metadata" do
      assert_equal 42, @song.metadata[:duration].round # as indifferent access
      assert_equal 42, @song.duration.round # as delegated method
    end
  end

end
