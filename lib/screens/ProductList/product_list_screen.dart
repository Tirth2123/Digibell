import 'package:Digibells/screens/ProductDetailsScreen/product_details_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../api_client/api_constans.dart';
import '../../app_screens/app_screens.dart';
import '../../utils/alert_utils.dart';
import '../../utils/app_styles.dart';
import '../../widgets/loader_widget.dart';
import 'package:Digibells/constants/app_constants.dart';
import 'package:Digibells/main.dart';
import 'package:Digibells/screens/ProductDetailsScreen/add_to_cart/bloc/add_to_cart_bloc.dart';
import 'package:Digibells/screens/ProductDetailsScreen/add_to_cart/bloc/add_to_cart_event.dart';
import 'package:Digibells/screens/ProductDetailsScreen/add_to_cart/bloc/add_to_cart_state.dart';
import 'package:Digibells/screens/shopping_cart/shopping_cart_screen.dart';
import 'bloc/product_list_bloc.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  static Widget create() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ProductListBloc>(create: (_) => ProductListBloc()),
        BlocProvider<AddToCartBloc>(create: (_) => AddToCartBloc()),
      ],
      child: const ProductListScreen(),
    );
  }

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final TextEditingController searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _sortOrder = 'default';
  final Map<dynamic, int> _cartQuantities = {};

  int get _totalCartItems => _cartQuantities.values.fold(0, (a, b) => a + b);

  void _openCart() {
    debugPrint('>>> _openCart tapped');
    if (prefs?.getBool(AppConstants.guestLogin) == true) {
      AlertUtils.showGuestUserDialog(context);
    } else {
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          builder: (_) => ShoppingCartScreen.create(0, ''),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchProducts(); // Load products as soon as the screen is entered
    searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Fetch all products initially
  void _fetchProducts() {
    BlocProvider.of<ProductListBloc>(context).add(
      PerformProductListEvent(
          page: 1, searchQuery: ""), // Empty searchQuery to fetch all products
    );
  }

  // Handle the search logic
  void _onSearchChanged() {
    final query = searchController.text.trim();
    BlocProvider.of<ProductListBloc>(context).add(
      PerformProductListEvent(page: 1, searchQuery: query),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.white,
      body: BlocConsumer<ProductListBloc, ProductListState>(
        listener: (context, state) async {
          if (state.isCompleted) {
            state.productListModel?.message ?? "";
          } else if (state.isFailed) {
            AlertUtils.showManuallyCloseDialogue(
                context, state.errorMsg!, 4, 'Oops!');
          }
        },
        builder: (context, state) {
          // Display the filtered or complete product list
          final rawProducts = state.productListModel?.data ?? [];
          final filteredProducts = rawProducts.where((p) {
            if (_selectedCategory == 'All') return true;
            final cat = _selectedCategory.toLowerCase();
            final name = (p.productName ?? '').toLowerCase();
            final desc = (p.description ?? '').toLowerCase();
            return name.contains(cat) || desc.contains(cat);
          }).toList();
          if (_sortOrder == 'low_high') {
            filteredProducts.sort((a, b) => (a.price ?? 0).compareTo(b.price ?? 0));
          } else if (_sortOrder == 'high_low') {
            filteredProducts.sort((a, b) => (b.price ?? 0).compareTo(a.price ?? 0));
          }

          return Stack(
            children: [
               Padding(
                padding: EdgeInsets.only(
                    left: 20.w, right: 20.w, top: 30.h, bottom: 10.h),
                child: Column(
                  children: [
                    // Search field + Cart button
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(11),
                              boxShadow: const [
                                BoxShadow(
                                  color: AppStyles.bordercolor,
                                  spreadRadius: 1,
                                  blurRadius: 1,
                                  offset: Offset(1, 1),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: searchController,
                              cursorColor: AppStyles.black,
                              decoration: InputDecoration(
                                hintText: 'Search',
                                hintStyle: AppStyles.black_17_w600
                                    .copyWith(fontWeight: FontWeight.w500),
                                suffixIcon: const Icon(
                                  Icons.search_sharp,
                                  color: AppStyles.black,
                                  size: 20,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(11),
                                  borderSide: BorderSide.none,
                                ),
                                filled: true,
                                fillColor: AppStyles.white,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _openCart,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                height: 48.h,
                                width: 48.h,
                                decoration: BoxDecoration(
                                  color: AppStyles.primary,
                                  borderRadius: BorderRadius.circular(11),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: AppStyles.bordercolor,
                                      spreadRadius: 1,
                                      blurRadius: 1,
                                      offset: Offset(1, 1),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.shopping_cart_outlined,
                                  color: Colors.white,
                                  size: 22.sp,
                                ),
                              ),
                              if (_totalCartItems > 0)
                                Positioned(
                                  right: -5,
                                  top: -5,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: Colors.white, width: 1.5),
                                    ),
                                    child: Text(
                                      '$_totalCartItems',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 30.h,
                    ),
                    SizedBox(height: 12.h),
                    // Small Offer Banner
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppStyles.primary, AppStyles.primary.withValues(alpha: 0.8)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.local_offer_outlined, color: Colors.white, size: 20.sp),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Text(
                              'Special Offer: Order custom QR stands & stickers with doorstep delivery!',
                              style: AppStyles.white_15_w500.copyWith(fontSize: 12.sp),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.h),
                    // Category & Price Filter Chips
                    SizedBox(
                      height: 36.h,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final cat in ['All', 'Home', 'Hotel', 'Car', 'Sticker'])
                            Padding(
                              padding: EdgeInsets.only(right: 8.w),
                              child: ChoiceChip(
                                label: Text(cat),
                                selected: _selectedCategory == cat,
                                selectedColor: AppStyles.primary,
                                labelStyle: TextStyle(
                                  color: _selectedCategory == cat ? Colors.white : AppStyles.black,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                                onSelected: (_) => setState(() => _selectedCategory = cat),
                              ),
                            ),
                          Padding(
                            padding: EdgeInsets.only(right: 8.w),
                            child: ActionChip(
                              avatar: Icon(Icons.sort, size: 15.sp, color: AppStyles.primary),
                              label: Text(
                                _sortOrder == 'low_high'
                                    ? 'Price: Low-High'
                                    : _sortOrder == 'high_low'
                                        ? 'Price: High-Low'
                                        : 'Sort Price',
                                style: TextStyle(fontSize: 12.sp),
                              ),
                              onPressed: () {
                                setState(() {
                                  _sortOrder = _sortOrder == 'default'
                                      ? 'low_high'
                                      : _sortOrder == 'low_high'
                                          ? 'high_low'
                                          : 'default';
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.h),
                    // Product grid
                    state.isLoading ? Expanded(child: LoaderWidget()) :  Expanded(
                      child: BlocListener<AddToCartBloc, AddToCartState>(
                        listener: (context, cartState) {
                          if (cartState.isCompleted) {
                            AlertUtils.showToast(cartState.addToCartModel?.message ?? 'Added to cart');
                          } else if (cartState.isFailed) {
                            AlertUtils.showToast(cartState.errorMsg ?? 'Failed to add to cart');
                          }
                        },
                        child: GridView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10.0,
                          mainAxisSpacing: 10.0,
                          childAspectRatio: 0.72,
                        ),
                        itemCount: filteredProducts.length,
                        itemBuilder: (context, index) {
                          var items = filteredProducts[index];
                          return InkWell(
                            onTap: () {
                              Navigator.pushNamed(context,  AppScreens.productDetailsScreen,arguments: {
                                'id': items.id ?? 0
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(9),
                                color: AppStyles.white,
                                boxShadow: const [
                                  BoxShadow(
                                    color: AppStyles.bordercolor,
                                    spreadRadius: 1,
                                    blurRadius: 1,
                                    offset: Offset(1, 1),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(9)),
                                    child: Image.network(
                                      "${APIConstants.imageUrl}${items.image ?? ""}",
                                      fit: BoxFit.contain,
                                      height: 110.h,
                                      width: double.infinity,
                                      errorBuilder: (context, error, stackTrace) {
                                        return const Icon(
                                          Icons.error,
                                          color: Colors.red,
                                        );
                                      },
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          height: 18.h,
                                          width: 120.w,
                                          child: Text(
                                            items.productName ?? "",
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                            style: AppStyles.black_14_w500.copyWith(
                                                fontWeight: FontWeight.w400),
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        SizedBox(
                                          height: 18.h,
                                          child: Row(
                                            children: [
                                              Text(
                                                "Rs.",
                                                style: AppStyles.black_14_w500
                                                    .copyWith(
                                                        fontWeight:
                                                            FontWeight.w600),
                                              ),
                                              SizedBox(
                                                width: 5.w,
                                              ),
                                              Text(
                                                "${items.price?.toString() ?? ""}/-",
                                                style: AppStyles.black_14_w500
                                                    .copyWith(
                                                        fontWeight:
                                                            FontWeight.w600),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: 6.h),
                                        SizedBox(
                                          width: double.infinity,
                                          height: 30.h,
                                          child: ElevatedButton(
                                            onPressed: () {
                                              if (prefs?.getBool(AppConstants.guestLogin) == true) {
                                                AlertUtils.showGuestUserDialog(context);
                                              } else {
                                                setState(() {
                                                  _cartQuantities[items.id] =
                                                      (_cartQuantities[items.id] ?? 0) + 1;
                                                });
                                                BlocProvider.of<AddToCartBloc>(context).add(
                                                  PerformAddToCartEvent(data: {
                                                    'productId': items.id,
                                                    'pricePerItem': items.price ?? 0,
                                                    'quantity': 1,
                                                  }),
                                                );
                                              }
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: (_cartQuantities[items.id] ?? 0) > 0
                                                  ? Colors.teal.shade700
                                                  : AppStyles.primary,
                                              padding: EdgeInsets.zero,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                            ),
                                            child: Text(
                                              (_cartQuantities[items.id] ?? 0) > 0
                                                  ? 'Added (${_cartQuantities[items.id]}) +'
                                                  : '+ Add to Cart',
                                              style: AppStyles.white_15_w500.copyWith(fontSize: 11.sp),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    ),
                    if (_totalCartItems > 0)
                      Padding(
                        padding: EdgeInsets.only(top: 8.h),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _openCart,
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                            decoration: BoxDecoration(
                              color: AppStyles.primary,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '$_totalCartItems item${_totalCartItems > 1 ? 's' : ''} in Cart',
                                  style: AppStyles.white_15_w500.copyWith(fontWeight: FontWeight.w600),
                                ),
                                Row(
                                  children: [
                                    Text(
                                      'View Cart',
                                      style: AppStyles.white_15_w500.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                    SizedBox(width: 4.w),
                                    Icon(Icons.arrow_forward_ios, color: Colors.white, size: 14.sp),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

            ],
          );
        },
      ),
    );
  }

// class _ProductListScreenState extends State<ProductListScreen> {
//   @override
//   void initState() {
//     // BlocProvider.of<ProductListBloc>(context).add(
//     //   PerformProductListEvent(page: 1, searchQuery: 10),
//     // );
//     searchController.addListener(_onSearchChanged);
//     _fetchProducts();
//     super.initState();
//   }
//   @override
//   void dispose() {
//     searchController.dispose();
//     super.dispose();
//   }
//
//   final TextEditingController searchController = TextEditingController();
//
//
//   void _onSearchChanged() {
//     final query = searchController.text.trim();
//     BlocProvider.of<ProductListBloc>(context).add(
//       PerformProductListEvent(page: 1, searchQuery: query),
//     );
//   }
//
//   void _fetchProducts() {
//     BlocProvider.of<ProductListBloc>(context).add(
//       PerformProductListEvent(page: 1, searchQuery: 10),
//     );
//   }
//   // List<ProductList> filteredProducts = [];
//
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppStyles.white,
//       body: BlocConsumer<ProductListBloc, ProductListState>(
//         listener: (context, state) async {
//           if (state.isCompleted) {
//             state.productListModel?.message ?? "";
//           } else if (state.isFailed) {
//             AlertUtils.showManuallyCloseDialogue(
//                 context, state.errorMsg!, 4, 'Oops!');
//           }
//         },
//         builder: (context, state) {
//           final filteredProducts = state.productListModel?.data ?? [];
//
//           return Padding(
//             padding: EdgeInsets.only(
//                 left: 20.w, right: 20.w, top: 30.h, bottom: 10.h),
//             child: Column(
//               children: [
//                 Container(
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(11),
//                     boxShadow: const [
//                       BoxShadow(
//                         color: AppStyles.bordercolor,
//                         spreadRadius: 1,
//                         blurRadius: 1,
//                         offset: Offset(1, 1),
//                       ),
//                     ],
//                   ),
//                   child: TextField(
//                     controller: searchController,
//                     cursorColor: AppStyles.black,
//                     decoration: InputDecoration(
//                       hintText: 'Search',
//                       hintStyle: AppStyles.black_17_w600
//                           .copyWith(fontWeight: FontWeight.w500),
//                       suffixIcon: const Icon(
//                         Icons.search_sharp,
//                         color: AppStyles.black,
//                         size: 20,
//                       ),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(11),
//                         borderSide: BorderSide.none,
//                       ),
//                       filled: true,
//                       fillColor: AppStyles.white,
//                     ),
//                   ),
//                 ),
//                 SizedBox(
//                   height: 30.h,
//                 ),
//                 Expanded(
//                   child: GridView.builder(
//                     gridDelegate:
//                         const SliverGridDelegateWithFixedCrossAxisCount(
//                       crossAxisCount: 2,
//                       crossAxisSpacing: 10.0,
//                       mainAxisSpacing: 10.0,
//                       mainAxisExtent: 185.0,
//                       // childAspectRatio: 0.97,
//                     ),
//                     // itemCount: state.productListModel?.data?.length ?? 0,
//                     itemCount: filteredProducts.length,
//                     itemBuilder: (context, index) {
//                       var items = state.productListModel?.data?[index];
//                       return InkWell(
//                         onTap: () {
//                           Navigator.pushNamed(
//                             context,
//                             AppScreens.productDetailsScreen,
//                           );
//                         },
//                         child: Container(
//                           // height: 110.h,
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(9),
//                             color: AppStyles.white,
//                             boxShadow: const [
//                               BoxShadow(
//                                 color: AppStyles.bordercolor,
//                                 spreadRadius: 1,
//                                 blurRadius: 1,
//                                 offset: Offset(1, 1),
//                               ),
//                             ],
//                           ),
//                           child: Column(
//                             children: [
//                               Container(
//                                 decoration: BoxDecoration(
//                                     borderRadius: BorderRadius.circular(9)),
//                                 child: Image.network(
//                                   "${APIConstants.imageUrl}${items?.image ?? ""}",
//                                   fit: BoxFit.fill,
//                                   height: 125,
//                                   width: double.infinity,
//                                   errorBuilder: (context, error, stackTrace) {
//                                     return const Icon(
//                                       Icons.error,
//                                       color: Colors.red,
//                                     );
//                                   },
//                                 ),
//                               ),
//                               Padding(
//                                 padding: const EdgeInsets.all(8.0),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     SizedBox(
//                                       width: 120.w,
//                                       child: Text(
//                                         items?.productName ?? "",
//                                         // "Qr Code with Sticker",
//                                         overflow: TextOverflow.ellipsis,
//                                         maxLines: 1,
//                                         style: AppStyles.black_14_w500.copyWith(
//                                             fontWeight: FontWeight.w400),
//                                       ),
//                                     ),
//                                     const SizedBox(height: 4),
//                                     Row(
//                                       children: [
//                                         Text(
//                                           "Rs.",
//                                           style: AppStyles.black_14_w500
//                                               .copyWith(
//                                                   fontWeight: FontWeight.w600),
//                                         ),
//                                         SizedBox(
//                                           width: 5.w,
//                                         ),
//                                         Text(
//                                           "${items?.price?.toString() ?? ""}/-",
//                                           // "200/-",
//                                           style: AppStyles.black_14_w500
//                                               .copyWith(
//                                                   fontWeight: FontWeight.w600),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
}
