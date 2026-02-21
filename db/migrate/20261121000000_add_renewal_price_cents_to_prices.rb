# frozen_string_literal: true

class AddRenewalPriceCentsToPrices < ActiveRecord::Migration[7.1]
  def change
    add_column :prices, :renewal_price_cents, :integer
  end
end
