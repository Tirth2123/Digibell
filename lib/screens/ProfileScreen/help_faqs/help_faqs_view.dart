import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../utils/app_styles.dart';
import '../../../../widgets/loader_widget.dart';
import 'bloc/help_faqs_bloc.dart';
import 'bloc/help_faqs_event.dart';
import 'bloc/help_faqs_state.dart';
import 'model/help_faqs_model.dart';

class HelpAndFaqScreen extends StatefulWidget {
  const HelpAndFaqScreen({Key? key}) : super(key: key);

  static Widget create() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<HelpFaqsBloc>(
          create: (_) => HelpFaqsBloc(),
        ),
      ],
      child: const HelpAndFaqScreen(),
    );
  }

  @override
  State<HelpAndFaqScreen> createState() => _HelpAndFaqScreenState();
}

class _HelpAndFaqScreenState extends State<HelpAndFaqScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _searchQuery = '';

  static const List<String> _categories = [
    'All',
    'Car Parking',
    'Video Doorbell',
    'Subscription',
    'Members',
    'General',
  ];

  static final List<Data> _defaultFaqs = [
    Data(
      category: 'Car Parking',
      displayOrder: 1,
      question: 'How do I activate my QR Car Parking Sticker?',
      answer:
          '1. Download the Digibells App from the Google Play Store or Apple App Store.\n'
          '2. Register your account by filling in the required details.\n'
          '3. Tap on Activate QR Code.\n'
          '4. Select Car Parking Sticker.\n'
          '5. Enter your name and vehicle registration number, then tap Submit.\n'
          '6. Tap on Activate QR Code at the top of the screen and scan the QR code on your physical sticker.\n'
          '7. Your QR Car Parking Sticker is now activated. Place the sticker on your vehicle in a clearly visible location.',
    ),
    Data(
      category: 'Video Doorbell',
      displayOrder: 2,
      question: 'How do I activate my QR Video Doorbell?',
      answer:
          '1. Download the Digibells App and register your account.\n'
          '2. Tap on Activate QR Code.\n'
          '3. Select Video Doorbell.\n'
          '4. Enter the required details, including your name and address.\n'
          '5. Tap on Submit.\n'
          '6. Tap on Activate QR Code at the top of the screen.\n'
          '7. Scan the QR code on your physical Video Doorbell sticker.',
    ),
    Data(
      category: 'Subscription',
      displayOrder: 3,
      question: 'Do I need to renew my subscription every year?',
      answer:
          'Yes. By default, Digibells products purchased through e-commerce platforms or our website come with a one-year subscription unless you have purchased a different subscription duration.\n\n'
          'You need to renew your subscription upon expiry to continue using the services. Your subscription also includes regular app updates and customer support throughout the subscription period.',
    ),
    Data(
      category: 'Subscription',
      displayOrder: 4,
      question: 'Will I receive calls after my subscription expires?',
      answer:
          'No. You will not receive calls through your QR code once your subscription expires. You must renew your subscription to continue using the services.',
    ),
    Data(
      category: 'Subscription',
      displayOrder: 5,
      question: 'How can I renew my subscription?',
      answer:
          'Open the Digibells App, view the available subscription plans, select your preferred plan and complete the renewal process.',
    ),
    Data(
      category: 'Subscription',
      displayOrder: 6,
      question: 'Can I upgrade my subscription plan?',
      answer:
          'Yes. You can explore the available subscription plans within the Digibells App and upgrade anytime.',
    ),
    Data(
      category: 'Members',
      displayOrder: 7,
      question: 'How can I add a family member or another person to my QR code?',
      answer:
          '1. Open the Digibells App.\n'
          '2. Go to the Members section.\n'
          '3. Tap on Add Member.\n'
          '4. Enter the member\'s name and mobile number.\n'
          '5. Send the invitation request.\n'
          '6. The invited member will receive a message and must accept the request.\n\n'
          'Once the request is accepted, the person will be added as a member.',
    ),
    Data(
      category: 'Members',
      displayOrder: 8,
      question: 'How many members can I add?',
      answer:
          'The number of members you can add depends on your active subscription plan. Please refer to your subscription plan details for the applicable member limit.',
    ),
    Data(
      category: 'General',
      displayOrder: 9,
      question: 'Where can I purchase a Digibells QR Kit?',
      answer:
          'You can purchase Digibells QR Kits through Amazon, Flipkart, the official Digibells website, or directly from the Store section of the Digibells App.',
    ),
    Data(
      category: 'General',
      displayOrder: 10,
      question: 'What if my QR sticker gets damaged? Do I need to purchase a new subscription?',
      answer:
          'No. You can order a replacement QR sticker separately without purchasing a new subscription if your existing subscription is active.',
    ),
    Data(
      category: 'Car Parking',
      displayOrder: 11,
      question: 'Can I use the two QR Car Parking Stickers on two different vehicles?',
      answer:
          'Yes. However, both stickers will display the same registered vehicle details.\n\n'
          'We recommend placing one sticker at the front and the other at the rear of the same vehicle for better visibility.',
    ),
    Data(
      category: 'Car Parking',
      displayOrder: 12,
      question: 'Where should I place my QR Car Parking Sticker?',
      answer:
          'Place the stickers in clearly visible and easily accessible locations at the front and rear of your vehicle. Ensure that the QR code is not obstructed and does not interfere with the driver\'s visibility.',
    ),
    Data(
      category: 'Video Doorbell',
      displayOrder: 13,
      question: 'Where should I install my QR Video Doorbell?',
      answer:
          'Install your QR Video Doorbell near your main entrance or door, where visitors can easily see and scan it using their smartphones.',
    ),
    Data(
      category: 'General',
      displayOrder: 14,
      question: 'Does the visitor need to download the Digibells App to contact me?',
      answer:
          'No. Visitors can simply scan the QR code using their smartphone camera and contact you without downloading the Digibells App.',
    ),
    Data(
      category: 'General',
      displayOrder: 15,
      question: 'Will my personal mobile number be visible to visitors?',
      answer:
          'No. Digibells allows visitors to contact you without revealing your personal mobile number through the QR calling service.',
    ),
    Data(
      category: 'General',
      displayOrder: 16,
      question: 'Does the QR sticker require batteries, electricity or wiring?',
      answer:
          'No. Digibells QR stickers do not require batteries, electricity or physical wiring.',
    ),
    Data(
      category: 'General',
      displayOrder: 17,
      question: 'Do I need an internet connection to receive calls?',
      answer:
          'Yes. An active internet connection is required to receive app-based calls through the Digibells App.',
    ),
    Data(
      category: 'General',
      displayOrder: 18,
      question: 'Does the visitor need an internet connection?',
      answer:
          'Yes. Visitors need an active internet connection to access the QR calling page and initiate an online call.',
    ),
    Data(
      category: 'General',
      displayOrder: 19,
      question: 'Can visitors scan my QR code using any smartphone?',
      answer:
          'Visitors can use an Android or iOS smartphone with a compatible QR code scanner and an active internet connection.',
    ),
    Data(
      category: 'General',
      displayOrder: 20,
      question: 'What should I do if I am not receiving calls or notifications?',
      answer:
          '• Check your internet connection.\n'
          '• Ensure your subscription is active.\n'
          '• Enable notification permissions for the Digibells App.\n'
          '• Check the app\'s background activity and battery settings.\n'
          '• Ensure you are using the latest version of the application.\n'
          '• Contact Digibells customer support if the issue persists.',
    ),
    Data(
      category: 'General',
      displayOrder: 21,
      question: 'What should I do if my QR code is not scanning?',
      answer:
          'Ensure the QR code is clean, undamaged and clearly visible. Try scanning it under proper lighting conditions. If the issue persists, contact customer support.',
    ),
    Data(
      category: 'General',
      displayOrder: 22,
      question: 'How can I contact Digibells customer support?',
      answer:
          'You can reach our customer support team by emailing info@digibellstechnologies.com or via the Contact Us section in the app.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    BlocProvider.of<HelpFaqsBloc>(context).add(
      PerformHelpFaqsEvent(),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text('Help & Support'),
        centerTitle: true,
      ),
      body: BlocConsumer<HelpFaqsBloc, HelpFaqsState>(
        listener: (context, state) {},
        builder: (context, state) {
          final apiFaqs = state.helpFaqsModel?.data;
          final allFaqs = (apiFaqs != null && apiFaqs.isNotEmpty)
              ? apiFaqs
              : _defaultFaqs;

          final q = _searchQuery.trim().toLowerCase();
          final filteredFaqs = allFaqs.where((item) {
            final matchesCat = _selectedCategory == 'All' ||
                (item.category ?? 'General').toLowerCase() ==
                    _selectedCategory.toLowerCase();
            final matchesQuery = q.isEmpty ||
                (item.question ?? '').toLowerCase().contains(q) ||
                (item.answer ?? '').toLowerCase().contains(q);
            return matchesCat && matchesQuery;
          }).toList();

          return Stack(
            children: [
              SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 28.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How can we help you?',
                      style: AppStyles.black_17_w600.copyWith(fontSize: 20.sp),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Find answers to frequently asked questions.',
                      style: AppStyles.greyColor_12_w500.copyWith(fontSize: 13.sp),
                    ),
                    SizedBox(height: 14.h),
                    TextField(
                      controller: _searchController,
                      onChanged: (val) => setState(() => _searchQuery = val),
                      decoration: InputDecoration(
                        hintText: 'Search your question...',
                        prefixIcon: const Icon(Icons.search, color: Colors.grey),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 14.w, vertical: 12.h),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppStyles.boderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppStyles.boderColor),
                        ),
                      ),
                    ),
                    SizedBox(height: 14.h),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _categories.map((cat) {
                          final selected = _selectedCategory == cat;
                          return Padding(
                            padding: EdgeInsets.only(right: 8.w),
                            child: ChoiceChip(
                              label: Text(cat),
                              selected: selected,
                              selectedColor: AppStyles.primary,
                              backgroundColor: Colors.white,
                              labelStyle: TextStyle(
                                color: selected ? Colors.white : AppStyles.black,
                                fontWeight: FontWeight.w500,
                                fontSize: 12.sp,
                              ),
                              side: BorderSide(
                                color: selected
                                    ? AppStyles.primary
                                    : AppStyles.boderColor,
                              ),
                              onSelected: (_) =>
                                  setState(() => _selectedCategory = cat),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'Frequently asked questions',
                      style: AppStyles.black_17_w600.copyWith(fontSize: 15.sp),
                    ),
                    SizedBox(height: 8.h),
                    if (filteredFaqs.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 28.h),
                        child: Center(
                          child: Text(
                            'No matching FAQs found.',
                            style: AppStyles.greyColor_12_w500
                                .copyWith(fontSize: 14.sp),
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredFaqs.length,
                        itemBuilder: (context, index) {
                          final item = filteredFaqs[index];
                          return CustomExpansionPanelContainer(
                            key: ValueKey('${item.question}_$index'),
                            question: item.question ?? '',
                            answer: item.answer ?? '',
                            isExpanded: item.isExpanded ?? false,
                          );
                        },
                      ),
                    SizedBox(height: 16.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(14.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppStyles.boderColor),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.support_agent,
                              color: AppStyles.primary, size: 28.sp),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Still need help?',
                                  style: AppStyles.black_17_w600
                                      .copyWith(fontSize: 14.sp),
                                ),
                                Text(
                                  'Contact Digibells Support',
                                  style: AppStyles.greyColor_12_w500
                                      .copyWith(fontSize: 12.sp),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              'Contact us',
                              style: TextStyle(
                                color: AppStyles.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 13.sp,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Visibility(
                visible: state.isLoading,
                child: LoaderWidget(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class CustomExpansionPanelContainer extends StatefulWidget {
  final String question;
  final String answer;
  final bool isExpanded;

  const CustomExpansionPanelContainer({
    super.key,
    required this.question,
    required this.answer,
    required this.isExpanded,
  });

  @override
  _CustomExpansionPanelContainerState createState() =>
      _CustomExpansionPanelContainerState();
}

class _CustomExpansionPanelContainerState
    extends State<CustomExpansionPanelContainer> {
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.isExpanded;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 6.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(color: AppStyles.boderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 2.h),
          childrenPadding:
              EdgeInsets.only(left: 14.w, right: 14.w, bottom: 14.h),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          expandedAlignment: Alignment.centerLeft,
          title: Text(
            widget.question,
            style: AppStyles.black_14_w500.copyWith(fontWeight: FontWeight.w600),
          ),
          trailing: Icon(
            _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
            color: AppStyles.primary,
          ),
          onExpansionChanged: (bool expanded) {
            setState(() {
              _isExpanded = expanded;
            });
          },
          children: [
            Text(
              widget.answer,
              style: AppStyles.greyColor_12_w500.copyWith(
                fontSize: 13.sp,
                height: 1.45,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
