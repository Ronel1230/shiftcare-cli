# lib/client_manager.rb
require "json"

module ShiftCare
  class ClientManager
    attr_reader :clients

    # Accepts either a path to a JSON file (String) or an Array of client hashes.
    def initialize(source)
      @clients = load_clients(source)
    end

    private

    def load_clients(source)
      data =
        case source
        when String
          raise ArgumentError, "File not found: #{source}" unless File.file?(source)
          JSON.parse(File.read(source))
        when Array
          source
        else
          raise ArgumentError, "Unsupported source type: #{source.class}"
        end

      # Ensure we always return an array of normalized hashes
      (data.is_a?(Array) ? data : []).map { |item| normalize_client(item) }
    rescue JSON::ParserError => e
      raise ArgumentError, "Invalid JSON: #{e.message}"
    end

    # Normalize keys and make missing fields safe
    def normalize_client(raw)
      raw_hash = raw.is_a?(Hash) ? raw.transform_keys(&:to_s) : {}
      # Prefer 'full_name' but fall back to 'name'
      raw_hash["full_name"] = raw_hash["full_name"] || raw_hash["name"]
      # Normalize email to a trimmed lowercase string (or empty string if missing)
      raw_hash["email"] = (raw_hash["email"] || "").to_s.strip
      raw_hash
    end

    public

    # Returns array of matching client hashes (safe for nil/missing values)
    def search_by_name(query)
      q = query.to_s.downcase
      return [] if q.empty?

      clients.select do |c|
        name = (c["full_name"] || "").to_s
        !name.empty? && name.downcase.include?(q)
      end
    end

    # Returns a hash { email_string => [client_hashes...] } for emails that appear > 1
    def find_duplicates
      grouped = clients.group_by { |c| (c["email"] || "").downcase.strip }
      # remove blank emails and groups of size 1
      grouped.reject { |email, arr| email.empty? || arr.size < 2 }
    end
  end
end
