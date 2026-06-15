class DashboardController < ApplicationController
before_action :authenticate_user!

  def index
    @wallets = current_user.wallets

    @order = current_user.orders.new

    @buy_orders = Order.where(market: "BTC_USD").buy.pending.order(price: :desc)
    @sell_orders = Order.where(market: "BTC_USD").sell.pending.order(price: :asc)

    @trades = Trade.where(market: "BTC_USD").order(created_at: :desc).limit(30)
  end
end
