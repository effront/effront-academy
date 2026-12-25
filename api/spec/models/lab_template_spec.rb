# frozen_string_literal: true

require "rails_helper"

RSpec.describe LabTemplate, type: :model do
  subject { build(:lab_template) }

  describe "validations" do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:docker_image) }
    it { should validate_uniqueness_of(:docker_image) }

    it "accepts a well formed sha256 digest" do
      template = build(:lab_template, image_digest: "sha256:#{'a' * 64}")
      expect(template).to be_valid
    end

    it "rejects a malformed digest" do
      template = build(:lab_template, image_digest: "sha256:xyz")
      expect(template).not_to be_valid
      expect(template.errors[:image_digest]).to be_present
    end

    it "allows a nil digest" do
      expect(build(:lab_template, image_digest: nil)).to be_valid
    end

    it "rejects tmpfs mounts that are not absolute paths" do
      template = build(:lab_template, tmpfs_mounts: ["tmp"])
      expect(template).not_to be_valid
      expect(template.errors[:tmpfs_mounts]).to be_present
    end

    it "accepts absolute tmpfs paths" do
      expect(build(:lab_template, tmpfs_mounts: ["/tmp", "/run"])).to be_valid
    end

    it "rejects cap_add entries that are not strings" do
      template = build(:lab_template, cap_add: [1])
      expect(template).not_to be_valid
      expect(template.errors[:cap_add]).to be_present
    end
  end

  describe "defaults" do
    it "is read_only by default" do
      expect(described_class.new.read_only).to be(true)
    end
  end

  describe "#resolved_image" do
    it "returns the plain image when no digest is set" do
      template = build(:lab_template, docker_image: "vendor/app", image_digest: nil)
      expect(template.resolved_image).to eq("vendor/app")
    end

    it "pins the image by digest when present" do
      template = build(:lab_template, docker_image: "vendor/app", image_digest: "sha256:#{'b' * 64}")
      expect(template.resolved_image).to eq("vendor/app@sha256:#{'b' * 64}")
    end

    it "replaces an existing digest reference with the pinned one" do
      template = build(:lab_template, docker_image: "vendor/app@sha256:#{'c' * 64}", image_digest: "sha256:#{'d' * 64}")
      expect(template.resolved_image).to eq("vendor/app@sha256:#{'d' * 64}")
    end
  end
end
