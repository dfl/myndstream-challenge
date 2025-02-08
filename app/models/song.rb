class Song < ApplicationRecord
  # Associations
  has_many :listening_events, class_name: "Ahoy::Event"

  # Validations
  validates :filepath, presence: true

  # Callbacks
  before_save :fetch_metadata, if: :new_record?

  # Attributes
  def metadata = IndifferentStruct.new(self[:metadata] || {}) # convenience wrapper
  delegate_missing_to :metadata


  delegate :track_progress, to: Song::ListeningEventService

  private

  def fetch_metadata
    tags = WahWah.open(filepath)
    self.metadata = %i[
      title artist album albumartist composer comments track track_total
      genre year disc disc_total lyrics duration bitrate sample_rate
      bit_depth file_size images
    ].index_with { |tag_name| tags.send(tag_name) }
  end

end
