# frozen_string_literal: true

module Users
  class Search
    DEFAULT_LIMIT = 5
    MAX_LIMIT = 20
    MIN_QUERY_LENGTH = 2

    def initialize(viewer:, query:, limit: nil)
      @viewer = viewer
      @query = query
      @limit = limit
    end

    def call
      normalized = normalize_query(@query)
      return [] if normalized.length < MIN_QUERY_LENGTH

      User.not_deleted
          .where("lower(username) LIKE ?", "#{sanitize_like(normalized)}%")
          .where.not(id: @viewer.id)
          .order(Arel.sql("lower(username) ASC"))
          .limit(clamped_limit)
          .select { |user| !@viewer.blocked?(user) }
    end

    private

    def normalize_query(raw)
      raw.to_s.strip.downcase.delete_prefix("@")
    end

    def sanitize_like(value)
      value.gsub(/[%_\\]/) { |char| "\\#{char}" }
    end

    def clamped_limit
      requested = @limit.to_i
      requested = DEFAULT_LIMIT if requested <= 0
      [ requested, MAX_LIMIT ].min
    end
  end
end
