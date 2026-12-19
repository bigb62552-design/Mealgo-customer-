import 'package:flutter/material.dart';

class MealGoScreenInfo {
  const MealGoScreenInfo(this.title, this.subtitle, this.icon, this.action, this.details);
  final String title;
  final String subtitle;
  final IconData icon;
  final String action;
  final List<String> details;
}

const mealGoCustomerScreens = <MealGoScreenInfo>[
  MealGoScreenInfo('Welcome', 'Karibu MealGo', Icons.waving_hand_outlined, 'Get started', ['Discover meals from restaurants around you.', 'Choose meals, place an order and follow delivery progress.']),
  MealGoScreenInfo('Home', 'Find something delicious', Icons.home_outlined, 'Explore meals', ['Popular categories', 'Trending meals and nearby restaurants']),
  MealGoScreenInfo('Search', 'Search meals and restaurants', Icons.search, 'Search', ['Search by meal name', 'Search by restaurant']),
  MealGoScreenInfo('Meal details', 'Everything about this meal', Icons.restaurant_menu, 'Add to cart', ['Meal photo and description', 'Price, rating and quantity']),
  MealGoScreenInfo('Restaurant details', 'Explore the restaurant', Icons.storefront_outlined, 'View menu', ['Restaurant information and opening status', 'Menu, ratings and delivery estimate']),
  MealGoScreenInfo('Cart', 'Review your items', Icons.shopping_bag_outlined, 'Continue to checkout', ['Meal quantities and item totals', 'Subtotal and delivery estimate']),
  MealGoScreenInfo('Checkout', 'Confirm your order', Icons.shopping_cart_checkout, 'Continue', ['Delivery address', 'Order summary and fees']),
  MealGoScreenInfo('Address book', 'Your saved delivery locations', Icons.location_on_outlined, 'Add address', ['Home, work and other saved locations', 'Choose a default delivery address']),
  MealGoScreenInfo('Add address', 'Add a delivery location', Icons.add_location_alt_outlined, 'Save address', ['Address label and recipient', 'Street, landmark and location pin']),
  MealGoScreenInfo('Payment methods', 'Choose how to pay', Icons.payment_outlined, 'Continue', ['Cash on delivery', 'Mobile money and other enabled methods']),
  MealGoScreenInfo('Place order', 'Review before placing', Icons.fact_check_outlined, 'Place order', ['Final amount and payment choice', 'Confirm order details']),
  MealGoScreenInfo('Order success', 'Your order has been received', Icons.check_circle_outline, 'Track order', ['Order reference', 'Next steps and estimated delivery']),
  MealGoScreenInfo('My orders', 'Your order history', Icons.receipt_long_outlined, 'View order', ['Current orders', 'Past and cancelled orders']),
  MealGoScreenInfo('Order details', 'Order information', Icons.receipt_outlined, 'Track order', ['Items, totals and address', 'Order status and support']),
  MealGoScreenInfo('Live tracking', 'Follow your delivery', Icons.map_outlined, 'View order', ['Delivery progress and ETA', 'Rider contact when assigned']),
  MealGoScreenInfo('Notifications', 'MealGo updates', Icons.notifications_none, 'Open update', ['Order status updates', 'Offers and account notices']),
  MealGoScreenInfo('Favorites', 'Your saved meals', Icons.favorite_border, 'Explore favorites', ['Saved meals and restaurants', 'Quickly add a favourite meal to cart']),
  MealGoScreenInfo('Offers', 'Deals and promotions', Icons.local_offer_outlined, 'Apply offer', ['Available promo codes', 'Offer conditions and expiry']),
  MealGoScreenInfo('MealGo Wallet', 'Your wallet overview', Icons.account_balance_wallet_outlined, 'View transactions', ['Wallet balance', 'Top-ups, refunds and cashback history']),
  MealGoScreenInfo('Transactions', 'Wallet activity', Icons.swap_horiz, 'View transaction', ['Credits and debits', 'Transaction references and dates']),
  MealGoScreenInfo('Chat support', 'Talk to MealGo support', Icons.chat_bubble_outline, 'Start chat', ['Order-related conversations', 'Customer support messages']),
  MealGoScreenInfo('Help center', 'How can we help?', Icons.help_outline, 'Find an answer', ['Ordering and payment help', 'Delivery and account help']),
  MealGoScreenInfo('Report issue', 'Tell us what went wrong', Icons.report_problem_outlined, 'Submit report', ['Select an order or topic', 'Describe the issue and attach evidence']),
  MealGoScreenInfo('Reviews', 'Customer feedback', Icons.reviews_outlined, 'Write a review', ['Restaurant and meal reviews', 'Read community feedback']),
  MealGoScreenInfo('Rate order', 'Rate your experience', Icons.star_outline, 'Submit rating', ['Rate food and delivery', 'Add an optional comment']),
  MealGoScreenInfo('Reorder', 'Order a previous favourite again', Icons.replay, 'Add items again', ['Previous order items', 'Check current availability and prices']),
  MealGoScreenInfo('Scheduled orders', 'Plan a meal ahead', Icons.schedule, 'Schedule order', ['Choose date and delivery window', 'Confirm restaurant availability']),
  MealGoScreenInfo('Group order', 'Order together', Icons.groups_outlined, 'Create group order', ['Invite people to add meals', 'Review combined order']),
  MealGoScreenInfo('Language', 'Choose app language', Icons.language, 'Save language', ['English', 'Kiswahili']),
  MealGoScreenInfo('Account settings', 'Manage your account', Icons.settings_outlined, 'Save changes', ['Personal details and preferences', 'Privacy, security and sign out']),
];

class MealGoFeatureScreen extends StatelessWidget {
  const MealGoFeatureScreen({super.key, required this.info});
  final MealGoScreenInfo info;

  @override
  Widget build(BuildContext context) {
    final coral = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: Text(info.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B4A),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(info.icon, color: Colors.white, size: 34),
              const SizedBox(height: 22),
              Text(info.title, style: const TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(info.subtitle, style: const TextStyle(color: Colors.white, fontSize: 14)),
            ]),
          ),
          const SizedBox(height: 22),
          const Text('Overview', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          ...info.details.map((detail) => Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            child: ListTile(leading: Icon(Icons.check_circle_outline, color: coral), title: Text(detail)),
          )),
          const SizedBox(height: 18),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF6B4A), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${info.action}: backend integration is still pending.'))),
            child: Text(info.action),
          ),
          const SizedBox(height: 12),
          const Text('Prototype screen: live account, payment, map and order services will be connected during backend integration.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 12)),
        ],
      ),
    );
  }
}
