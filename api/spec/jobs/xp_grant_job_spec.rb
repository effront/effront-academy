# frozen_string_literal: true

require "rails_helper"

RSpec.describe XpGrantJob, type: :job do
  let(:user) { create(:user) }

  describe "#perform" do
    it "concede XP de conclusao de sala (room_complete e um event_type valido)" do
      expect do
        described_class.perform_now(user.id, :room_complete, 50,
                                    source_type: "Lesson", source_id: SecureRandom.uuid)
      end.to change(XpEvent, :count).by(1)

      event = XpEvent.order(:created_at).last
      expect(event.event_type).to eq("room_complete")
      expect(event.points).to eq(50)
    end

    it "nao duplica XP para a mesma fonte" do
      lesson_id = SecureRandom.uuid
      described_class.perform_now(user.id, :room_complete, 50, source_type: "Lesson", source_id: lesson_id)

      expect do
        described_class.perform_now(user.id, :room_complete, 50, source_type: "Lesson", source_id: lesson_id)
      end.not_to change(XpEvent, :count)
    end
  end
end
