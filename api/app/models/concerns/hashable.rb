# frozen_string_literal: true

module Hashable
  extend ActiveSupport::Concern

  included do
    def hashid
      return nil if id.blank?

      numeric_id = uuid_to_numeric(id)
      hashids_instance.encode(numeric_id)
    rescue StandardError => e
      Rails.logger.error "[HASHID] Failed to encode #{self.class.name}##{id}: #{e.message}"
      nil
    end

    alias_method :to_hashid, :hashid

    private

    def hashids_instance
      salt = ENV.fetch("HASHID_SALT", "development_fallback_salt")
      min_length = ENV.fetch("HASHID_MIN_LENGTH", "8").to_i
      alphabet = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
      full_salt = "#{salt}#{self.class.table_name}"
      Hashids.new(full_salt, min_length, alphabet)
    end

    def uuid_to_numeric(uuid)
      uuid.delete("-").to_i(16)
    end
  end

  class_methods do
    def find_by_hashid(hashid)
      return nil if hashid.blank?

      numeric_id = hashids_instance.decode(hashid).first
      return nil if numeric_id.nil?

      uuid = numeric_to_uuid(numeric_id)
      find_by(id: uuid)
    rescue StandardError => e
      Rails.logger.error "[HASHID] Failed to decode '#{hashid}' for #{name}: #{e.message}"
      nil
    end

    def find_by_hashid!(hashid)
      find_by_hashid(hashid) or raise ActiveRecord::RecordNotFound, "Couldn't find #{name} with hashid=#{hashid}"
    end

    def hashids_instance
      salt = ENV.fetch("HASHID_SALT", "development_fallback_salt")
      min_length = ENV.fetch("HASHID_MIN_LENGTH", "8").to_i
      alphabet = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
      full_salt = "#{salt}#{table_name}"
      Hashids.new(full_salt, min_length, alphabet)
    end

    def numeric_to_uuid(numeric)
      hex = numeric.to_s(16).rjust(32, "0")
      "#{hex[0..7]}-#{hex[8..11]}-#{hex[12..15]}-#{hex[16..19]}-#{hex[20..31]}"
    end
  end
end
