# frozen_string_literal: true

class AddYoutubeAndRedditToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :youtube_url, :string
    add_column :users, :reddit_url, :string
  end
end
