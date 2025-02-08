require "test_helper"

class SongTest < ActiveSupport::TestCase

  context "associations" do
    should have_one_attached(:file)
    should have_many(:listening_events)
  end

  context "validations" do
    should "validate audio format" do
      filepath = File.expand_path("../fixtures/files/test.jpg", __dir__)
      assert_raises(ActiveRecord::RecordInvalid) {
        song = Song.import!(filepath)
        assert_includes "must be an audio file", song.errors[:file]
      }
    end
  end
  
  context "create" do
    setup do
      filepath = File.expand_path("../fixtures/files/test2.mp3", __dir__)
      @song = Song.import!(filepath)
      # @song = Song.new(filepath:)
      # @song.file.attach(
      #   io: File.open(filepath),
      #   filename: File.basename(filepath),
      #   content_type: 'audio/mpeg'
      # )
      # @song.filepath = filepath
      # @song.save!
      # @song.extract_metadata
      # sleep(0.5) until @song.send(:file_path_on_disk).present? && @song.metadata.present?
    end

    should "fetch metadata" do
      assert_equal 42, @song.metadata[:duration].round # as indifferent access
      assert_equal 42, @song.duration.round # as delegated method
    end
  end

end
