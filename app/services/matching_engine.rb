class MatchingEngine
  def self.process(order_id)
        new(order_id).match!
  end

  def initialize(order_id)
    @order = Order.find_by(id: order_id)
  end

  def match!
    Order.transaction do
      @order.lock!("FOR UPDATE")

      return if !@order.pending?

      if @order.buy_order?
        counter_orders = Order.lock("FOR UPDATE")
                              .where(market: @order.market)
                              .sell
                              .pending
                              .where("price <= ?", @order.price)
                              .order(price: :asc)
      else
        counter_orders = Order.lock("FOR UPDATE")
                              .where(market: @order.market)
                              .buy
                              .pending
                              .where("price >= ?", @order.price)
                              .order(price: :desc)
      end

      counter_orders.each do |counter_order|
        break if @order.quantity <= 0

        next if !counter_order.pending? || counter_order.quantity <= 0

        match_quantity = [ @order.quantity, counter_order.quantity ].min
        match_price = counter_order.price

        Trade.transaction do
          buyer  = @order.buy_order? ? @order.user : counter_order.user
          seller = @order.sell_order? ? @order.user : counter_order.user

          buyer_usd_wallet  = buyer.wallets.lock("FOR UPDATE").find_by!(currency: "USD")
          buyer_btc_wallet  = buyer.wallets.lock("FOR UPDATE").find_by!(currency: "BTC")
          seller_usd_wallet = seller.wallets.lock("FOR UPDATE").find_by!(currency: "USD")
          seller_btc_wallet = seller.wallets.lock("FOR UPDATE").find_by!(currency: "BTC")

          usd_amount = match_quantity * match_price

          Trade.create!(
            market: @order.market,
            price: match_price,
            quantity: match_quantity,
            buyer: buyer,
            seller: seller
          )

          buyer_usd_wallet.update!(balance: buyer_usd_wallet.balance - usd_amount)
          buyer_btc_wallet.update!(balance: buyer_btc_wallet.balance + match_quantity)
          seller_btc_wallet.update!(balance: seller_btc_wallet.balance - match_quantity)
          seller_usd_wallet.update!(balance: seller_usd_wallet.balance + usd_amount)

          @order.update!(quantity: @order.quantity - match_quantity)
          counter_order.update!(quantity: counter_order.quantity - match_quantity)

          counter_order.update!(status: :completed) if counter_order.quantity <= 0
        end
      end

      @order.update!(status: :completed) if @order.quantity <= 0
    end
  end
end
