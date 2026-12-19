import 'package:flutter/material.dart';
import '../data/sample_data.dart';
import '../models/meal.dart';
import '../state/cart_store.dart';
import '../widgets/mealgo_logo.dart';

class MealGoScreenInfo {
  const MealGoScreenInfo(this.title, this.subtitle, this.icon, this.action, this.details);
  final String title, subtitle, action;
  final IconData icon;
  final List<String> details;
}

const mealGoCustomerScreens = <MealGoScreenInfo>[
  MealGoScreenInfo('Welcome','Karibu MealGo',Icons.waving_hand_outlined,'Get started',['Discover meals from restaurants around you.','Order and follow delivery progress.']),
  MealGoScreenInfo('Home','Find something delicious',Icons.home_outlined,'Explore meals',['Popular categories','Trending meals and restaurants']),
  MealGoScreenInfo('Search','Search meals and restaurants',Icons.search,'Search',['Search by meal name','Search by restaurant']),
  MealGoScreenInfo('Meal details','Everything about this meal',Icons.restaurant_menu,'Add to cart',['Meal photo and description','Price, rating and quantity']),
  MealGoScreenInfo('Restaurant details','Explore the restaurant',Icons.storefront_outlined,'View menu',['Restaurant information','Menu, ratings and delivery estimate']),
  MealGoScreenInfo('Cart','Review your items',Icons.shopping_bag_outlined,'Checkout',['Meal quantities','Subtotal and delivery estimate']),
  MealGoScreenInfo('Checkout','Confirm your order',Icons.shopping_cart_checkout,'Continue',['Delivery address','Order summary and fees']),
  MealGoScreenInfo('Address book','Saved delivery locations',Icons.location_on_outlined,'Add address',['Home and work locations','Default delivery address']),
  MealGoScreenInfo('Add address','Add a delivery location',Icons.add_location_alt_outlined,'Save address',['Address label and recipient','Street, landmark and location pin']),
  MealGoScreenInfo('Payment methods','Choose how to pay',Icons.payment_outlined,'Continue',['Cash on delivery','Mobile money methods']),
  MealGoScreenInfo('Place order','Review before placing',Icons.fact_check_outlined,'Place order',['Final amount and payment choice','Confirm order details']),
  MealGoScreenInfo('Order success','Your order has been received',Icons.check_circle_outline,'Track order',['Order reference','Estimated delivery']),
  MealGoScreenInfo('My orders','Your order history',Icons.receipt_long_outlined,'View order',['Current orders','Past and cancelled orders']),
  MealGoScreenInfo('Order details','Order information',Icons.receipt_outlined,'Track order',['Items, totals and address','Order status and support']),
  MealGoScreenInfo('Live tracking','Follow your delivery',Icons.map_outlined,'View order',['Delivery progress and ETA','Rider contact when assigned']),
  MealGoScreenInfo('Notifications','MealGo updates',Icons.notifications_none,'Open update',['Order status updates','Offers and account notices']),
  MealGoScreenInfo('Favorites','Your saved meals',Icons.favorite_border,'Explore favorites',['Saved meals and restaurants','Quick add to cart']),
  MealGoScreenInfo('Offers','Deals and promotions',Icons.local_offer_outlined,'Apply offer',['Available promo codes','Offer conditions and expiry']),
  MealGoScreenInfo('MealGo Wallet','Your wallet overview',Icons.account_balance_wallet_outlined,'View transactions',['Wallet balance','Top-ups and cashback history']),
  MealGoScreenInfo('Transactions','Wallet activity',Icons.swap_horiz,'View transaction',['Credits and debits','References and dates']),
  MealGoScreenInfo('Chat support','Talk to MealGo support',Icons.chat_bubble_outline,'Send message',['Order conversations','Support messages']),
  MealGoScreenInfo('Help center','How can we help?',Icons.help_outline,'Find an answer',['Ordering and payment help','Delivery and account help']),
  MealGoScreenInfo('Report issue','Tell us what went wrong',Icons.report_problem_outlined,'Submit report',['Select an order or topic','Describe the issue']),
  MealGoScreenInfo('Reviews','Customer feedback',Icons.reviews_outlined,'Write a review',['Restaurant and meal reviews','Read feedback']),
  MealGoScreenInfo('Rate order','Rate your experience',Icons.star_outline,'Submit rating',['Rate food and delivery','Add a comment']),
  MealGoScreenInfo('Reorder','Order a previous favourite again',Icons.replay,'Add items again',['Previous order items','Check availability and prices']),
  MealGoScreenInfo('Scheduled orders','Plan a meal ahead',Icons.schedule,'Schedule order',['Choose date and delivery window','Confirm availability']),
  MealGoScreenInfo('Group order','Order together',Icons.groups_outlined,'Create group order',['Invite people','Review combined order']),
  MealGoScreenInfo('Language','Choose app language',Icons.language,'Save language',['English','Kiswahili']),
  MealGoScreenInfo('Account settings','Manage your account',Icons.settings_outlined,'Save changes',['Personal details and preferences','Privacy, security and sign out']),
];

class MealGoFeatureScreen extends StatefulWidget {
  const MealGoFeatureScreen({super.key, required this.info, this.cartStore});
  final MealGoScreenInfo info;
  final CartStore? cartStore;
  @override
  State<MealGoFeatureScreen> createState() => _MealGoFeatureScreenState();
}

class _MealGoFeatureScreenState extends State<MealGoFeatureScreen> {
  final _form = GlobalKey<FormState>();
  final _value = TextEditingController();
  String _choice = 'Cash on delivery';
  int _quantity = 1, _rating = 5;
  @override
  void dispose() { _value.dispose(); super.dispose(); }
  void _notice(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    return Scaffold(
      appBar: AppBar(title: Text(info.title)),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: const Color(0xFFFF6B4A), borderRadius: BorderRadius.circular(26)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (info.title == 'Welcome') ...[
            const MealGoLogo(light: true),
            const SizedBox(height: 20),
          ] else ...[
            Icon(info.icon, color: Colors.white, size: 34),
            const SizedBox(height: 20),
          ],
          Text(info.title, style: const TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6), Text(info.subtitle, style: const TextStyle(color: Colors.white)),
        ])),
        const SizedBox(height: 18),
        ..._screenBody(info.title),
        const SizedBox(height: 16),
        const Text('MealGo demo: live account, payment, maps and order services require backend integration.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 12)),
      ]),
    );
  }

  List<Widget> _screenBody(String title) {
    if (title == 'Meal details' || title == 'Restaurant details' || title == 'Favorites' || title == 'Reorder') {
      return [...sampleMeals.take(title == 'Meal details' ? 1 : 4).map(_mealCard),
        if (title == 'Meal details') ...[
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton(onPressed: () => setState(() => _quantity = (_quantity - 1).clamp(1, 20).toInt()), icon: const Icon(Icons.remove_circle_outline)),
            Text(_quantity.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
            IconButton(onPressed: () => setState(() => _quantity = (_quantity + 1).clamp(1, 20).toInt()), icon: const Icon(Icons.add_circle_outline)),
          ]),
          _button('Add to cart', () { final cart = widget.cartStore; if (cart == null) return _notice('Cart unavailable'); for (var i=0;i<_quantity;i++) { cart.add(sampleMeals.first); } _notice('Meal added to cart'); }),
        ],
      ];
    }
    if (title == 'Live tracking') return [
      _panel('Delivery status','Map and rider location appear when a real order and rider are assigned.'),
      _step('Order received',true),_step('Restaurant preparing',false),_step('Rider picked up',false),_step('Delivered',false),
    ];
    if (title == 'MealGo Wallet' || title == 'Transactions') return [
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: const Color(0xFF24201F),borderRadius: BorderRadius.circular(20)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start,children:[Text('MEALGO WALLET',style:TextStyle(color:Colors.white70)),SizedBox(height:12),Text('TSh 0',style:TextStyle(color:Colors.white,fontSize:30,fontWeight:FontWeight.w900)),Text('Demo balance — not real money',style:TextStyle(color:Colors.white70))])),
      _panel('Transactions','No wallet transactions in demo mode.'),
    ];
    if (title == 'Payment methods' || title == 'Checkout' || title == 'Place order') return [
      if (title != 'Payment methods') ...[_field('Delivery address','Street, ward, district'),_field('Phone number','07XXXXXXXX',keyboard:TextInputType.phone)],
      const Text('Select payment method',style:TextStyle(fontWeight:FontWeight.w800)),
      ...['Cash on delivery','M-Pesa','Tigo Pesa','Airtel Money'].map((v)=>RadioListTile<String>(contentPadding:EdgeInsets.zero,value:v,groupValue:_choice,title:Text(v),onChanged:(x)=>setState(()=>_choice=x!))),
      _panel('Order summary','The live subtotal, delivery fee and final amount will be calculated by the server.'),
      _button(title == 'Payment methods' ? 'Save payment method' : 'Confirm details',()=>_notice('Saved locally for preview. Payment processing is not connected.')),
    ];
    if (title == 'Address book' || title == 'Add address') return [
      _field('Address label','Home / Work'),_field('Recipient name','Full name'),_field('Phone number','07XXXXXXXX',keyboard:TextInputType.phone),_field('Street and area','Street, ward, district'),_field('Landmark','Nearby landmark'),
      _button('Save address',()=>_notice('Address form ready; secure account storage is not connected.')),
    ];
    if (title == 'Rate order' || title == 'Reviews') return [
      _panel('Your feedback','Rate the meal and delivery experience.'),
      Row(mainAxisAlignment:MainAxisAlignment.center,children:List.generate(5,(i)=>IconButton(onPressed:()=>setState(()=>_rating=i+1),icon:Icon(i<_rating?Icons.star:Icons.star_border,color:const Color(0xFFFF6B4A),size:32)))),
      _field('Comment','Write your review',lines:4),_button('Submit review',()=>_notice('Review saved in this preview only.')),
    ];
    if (title == 'Chat support' || title == 'Report issue' || title == 'Group order' || title == 'Scheduled orders' || title == 'Offers' || title == 'Account settings') {
      final fields = switch(title) {
        'Chat support' => [('Message','Type your message')],
        'Report issue' => [('Order reference','MG-00001'),('Describe issue','Tell us what happened')],
        'Group order' => [('Group name','Lunch team'),('Invite contact','Phone or email')],
        'Scheduled orders' => [('Delivery date','YYYY-MM-DD'),('Delivery time','e.g. 13:00'),('Address','Delivery location')],
        'Offers' => [('Promo code','Enter code')],
        _ => [('Full name','Your name'),('Email','name@example.com'),('Phone','07XXXXXXXX')],
      };
      return [...fields.map((f)=>_field(f.$1,f.$2,lines:f.$1.contains('Describe')||f.$1=='Message'?4:1)),_button(widget.info.action,()=>_notice('Form validated for preview. Server submission is not connected.'))];
    }
    if (title == 'Language') return [
      ...['English','Kiswahili'].map((v)=>RadioListTile<String>(contentPadding:EdgeInsets.zero,value:v,groupValue:_choice,title:Text(v),onChanged:(x)=>setState(()=>_choice=x!))),
      _button('Save language',()=>_notice('Language preference selected for preview.')),
    ];
    if (title == 'My orders' || title == 'Order details' || title == 'Order success' || title == 'Notifications' || title == 'Help center' || title == 'Welcome') {
      return [...widget.info.details.map((d)=>_panel('MealGo',d)),_button(widget.info.action,()=>_notice('This action needs live MealGo services.'))];
    }
    return [...widget.info.details.map((d)=>_panel('Included',d)),_button(widget.info.action,()=>_notice('This feature is ready for backend integration.'))];
  }

  Widget _mealCard(Meal meal) => Card(child:ListTile(leading:CircleAvatar(backgroundColor:const Color(0xFFFFE3DB),child:Text(meal.emoji)),title:Text(meal.name,style:const TextStyle(fontWeight:FontWeight.w800)),subtitle:Text(meal.restaurant+' • TSh '+meal.price.toString()),trailing:IconButton(onPressed:(){widget.cartStore?.add(meal);_notice('Added to cart');},icon:const Icon(Icons.add_circle,color:Color(0xFFFF6B4A)))));
  Widget _field(String label,String hint,{TextInputType keyboard=TextInputType.text,int lines=1})=>Padding(padding:const EdgeInsets.only(bottom:12),child:TextFormField(key:ValueKey(label),keyboardType:keyboard,maxLines:lines,decoration:InputDecoration(labelText:label,hintText:hint)));
  Widget _panel(String title,String body)=>Card(margin:const EdgeInsets.only(bottom:10),child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.w900)),const SizedBox(height:5),Text(body,style:const TextStyle(color:Colors.black54))])));
  Widget _button(String label,VoidCallback action)=>Padding(padding:const EdgeInsets.symmetric(vertical:12),child:SizedBox(width:double.infinity,child:FilledButton(style:FilledButton.styleFrom(backgroundColor:const Color(0xFFFF6B4A),foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(vertical:16)),onPressed:action,child:Text(label))));
  Widget _step(String label,bool active)=>ListTile(leading:Icon(active?Icons.check_circle:Icons.radio_button_unchecked,color:active?const Color(0xFFFF6B4A):Colors.grey),title:Text(label));
}
