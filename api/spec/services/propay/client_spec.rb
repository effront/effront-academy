# frozen_string_literal: true

require "rails_helper"

RSpec.describe Propay::Client do
  describe "#configured?" do
    it "is false quando PROPAY_JWT_SECRET nao esta setado" do
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with("PROPAY_JWT_SECRET").and_return(nil)

      expect(described_class.new.configured?).to be false
    end

    it "is true quando o secret esta presente" do
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with("PROPAY_JWT_SECRET").and_return("s3cr3t")

      expect(described_class.new.configured?).to be true
    end
  end

  describe "#initialize" do
    it "nao estoura quando o secret esta ausente (degrada via configured?)" do
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with("PROPAY_JWT_SECRET").and_return(nil)

      expect { described_class.new }.not_to raise_error
    end
  end
end
