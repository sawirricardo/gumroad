# frozen_string_literal: true

module Subscription::Restartable
  def restartable_for_product_and_buyer(product:, buyer:)
    return nil unless product.is_recurring_billing

    restartable_for_product(product)
      .where(user_id: buyer.id)
      .order(created_at: :desc)
      .first
  end

  def restartable_for_product_and_email(product:, email:)
    return nil unless product.is_recurring_billing

    restartable_for_product(product)
      .joins(:original_purchase)
      .where(purchases: { email: email.to_s.downcase.strip })
      .order(created_at: :desc)
      .first
  end

  def active_for_product_and_buyer(product:, buyer:)
    return nil unless product.is_recurring_billing

    where(link_id: product.id)
      .where(ended_at: nil)
      .where(failed_at: nil)
      .where("cancelled_at IS NULL OR cancelled_at > ?", Time.current)
      .where(user_id: buyer.id)
      .lock
      .first
  end

  def active_for_product_and_email(product:, email:)
    return nil unless product.is_recurring_billing

    where(link_id: product.id)
      .where(ended_at: nil)
      .where(failed_at: nil)
      .where("cancelled_at IS NULL OR cancelled_at > ?", Time.current)
      .joins(:original_purchase)
      .where(purchases: { email: email.to_s.downcase.strip })
      .lock
      .first
  end

  private
    def restartable_for_product(product)
      where(link_id: product.id)
        .where.not(deactivated_at: nil)
        .not_cancelled_by_admin
        .where(<<~SQL.squish, flag_mapping["flags"][:is_installment_plan])
          ended_at IS NULL OR
          (ended_at IS NOT NULL AND charge_occurrence_count IS NOT NULL AND subscriptions.flags & ? = 0)
        SQL
    end
end
