class Song < ApplicationRecord
  broadcasts_refreshes
  
  # Associations
  has_one_attached :file
  has_many :events, class_name: "Ahoy::Event"

  # Validations
  validates :filename, presence: true, uniqueness: true
  validates :file, presence: true
  validate :validate_audio_format

  # Callbacks
  before_validation :attach_uploaded_file, prepend: true

  # Attributes
  def metadata
    extract_metadata if self[:metadata].blank? && file_path_on_disk.present?
    IndifferentStruct.new(self[:metadata] || {}) # metadata also accessible by methods
  end
  delegate_missing_to :metadata

  # Virtual attribute / helper for file uploads
  attr_accessor :filepath
  def filepath=(path)   
    self.filename = File.basename(path)
  end

  def format
    File.extname(filename).delete(".")
  end

  def file_path_on_disk
    if ActiveStorage::Blob.service.is_a?(ActiveStorage::Service::DiskService)
      path = ActiveStorage::Blob.service.path_for(file.key)
      return path if File.exist?(path) # Ensure the file really exists
    end
  end

  # class method used by seeds and tests
  def self.import!(filepath)
    filename = File.basename(filepath)
    song = Song.find_or_initialize_by(filename:)
    # Explicitly attach file before save to pass validation
    song.file.attach(
      io: File.open(filepath),
      filename: filename,
      content_type: 'audio/mpeg'
    )
    song.filepath = filepath
    song.save!
    Rails.logger.debug{ "✅ Imported #{filepath}" }
    song
  rescue => e
    Rails.logger.debug{ "❌ Failed to import #{filepath}: #{e.message}" }
    raise e
  end

  private

  def validate_audio_format
    return unless file.attached?

    unless file.blob.content_type.start_with?("audio")
      errors.add(:file, "must be an audio file (MP3, WAV, FLAC, etc.)")
    end
  end

  def attach_uploaded_file
    return unless filepath.present? && File.exist?(filepath)
    self.file.attach(io: File.open(filepath), filename: File.basename(filepath))
  end

  def extract_metadata
    tags = WahWah.open(file_path_on_disk)
    self.metadata = %i[
      title artist album albumartist composer comments track track_total
      genre year disc disc_total lyrics duration bitrate sample_rate
      bit_depth file_size images
    ].index_with { |tag_name| tags.send(tag_name) }
    save
  end

end
