# frozen_string_literal: true

# Maps payment provider product IDs to entitlement tiers.
# Update these values with the actual product IDs from Hotmart/Kiwify dashboards.
#
# Tiers: free, essential, complete
#
# ENV format (comma-separated product_id:tier pairs):
#   PRODUCT_TIERS="abc123:essential,def456:complete,ghi789:essential"

Rails.application.config.x.product_tiers = begin
  tiers = {}

  if ENV["PRODUCT_TIERS"].present?
    ENV["PRODUCT_TIERS"].split(",").each do |entry|
      product_id, tier = entry.strip.split(":", 2)
      next if product_id.blank? || tier.blank?
      next unless tier.in?(%w[free essential complete])

      tiers[product_id] = tier
    end
  end

  Rails.logger.info("[PRODUCT_TIERS] Loaded #{tiers.size} product-to-tier mapping(s)") if tiers.any?

  tiers
end
