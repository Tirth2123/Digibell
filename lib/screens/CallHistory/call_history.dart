import 'package:Digibells/api_client/api_constans.dart';
import 'package:Digibells/api_models/api_status.dart';
import 'package:Digibells/screens/CallHistory/call_history/Repository/call_history_repository.dart';
import 'package:Digibells/screens/CallHistory/call_history/bloc/call_history_bloc.dart';
import 'package:Digibells/screens/CallHistory/call_history/bloc/call_history_event.dart';
import 'package:Digibells/screens/CallHistory/call_history/model/call_history_model.dart';
import 'package:Digibells/screens/CallHistory/call_history/model/callback_request_model.dart';
import 'package:Digibells/widgets/loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import '../../utils/app_styles.dart';
import '../../utils/capitalize_first_letter.dart';
import '../../utils/time_formatter.dart';
import 'call_history/bloc/call_history_state.dart';

class CallHistoryScreen extends StatefulWidget {
  final int initialTab;

  const CallHistoryScreen({super.key, this.initialTab = 0});

  static Widget create({int initialTab = 0}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<CallHistoryBloc>(create: (_) => CallHistoryBloc()),
      ],
      child: CallHistoryScreen(initialTab: initialTab),
    );
  }

  @override
  State<CallHistoryScreen> createState() => _CallHistoryScreenState();
}

class _CallHistoryScreenState extends State<CallHistoryScreen>
    with SingleTickerProviderStateMixin {
  final _repo = GetIt.I<CallHistoryRepository>();
  late TabController _tabController;

  List<CallbackRequestItem> _callbacks = [];
  bool _callbacksLoading = true;
  String? _initiatingCallbackId;

  List<CallData> _extraCalls = [];
  int _callsPage = 1;
  bool _hasMoreCalls = false;
  bool _loadingMoreCalls = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
    BlocProvider.of<CallHistoryBloc>(context).add(PerformCallHistoryEvent());
    _loadCallbacks();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadCallbacks() async {
    if (mounted) setState(() => _callbacksLoading = true);
    final res = await _repo.getCallbacks();
    if (!mounted) return;
    setState(() {
      _callbacksLoading = false;
      if (res.status == ApiStatus.success) {
        _callbacks = res.data?.data ?? [];
      }
    });
  }

  Future<void> _refreshCallHistory() async {
    _extraCalls.clear();
    _callsPage = 1;
    BlocProvider.of<CallHistoryBloc>(context).add(PerformCallHistoryEvent());
  }

  Future<void> _loadMoreCalls() async {
    if (_loadingMoreCalls || !_hasMoreCalls) return;
    setState(() => _loadingMoreCalls = true);
    final nextPage = _callsPage + 1;
    final res = await _repo.get(page: nextPage, limit: 20);
    if (!mounted) return;
    setState(() {
      _loadingMoreCalls = false;
      if (res.status == ApiStatus.success) {
        final more = res.data?.data ?? [];
        _extraCalls.addAll(more);
        _callsPage = nextPage;
        _hasMoreCalls = res.data?.hasMore ?? false;
      }
    });
  }

  Future<void> _handleCallBack(CallbackRequestItem item) async {
    if (item.id == null || _initiatingCallbackId != null) return;
    setState(() => _initiatingCallbackId = item.id);
    final res = await _repo.initiateCallback(item.id!);
    if (!mounted) return;
    setState(() => _initiatingCallbackId = null);

    if (res.status == ApiStatus.success) {
      setState(() {
        item.status = 'initiating';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            res.data ?? 'Callback initiated. Your phone will ring shortly.',
          ),
          backgroundColor: AppStyles.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.errorMsg ?? 'Could not initiate callback'),
          backgroundColor: AppStyles.red,
        ),
      );
    }
  }

  int get _pendingCallbackCount =>
      _callbacks.where((c) => c.canCallBack).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.primary,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── Header ───────────────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 14.h),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back, color: AppStyles.white),
                  ),
                  Expanded(
                    child: Text(
                      "Call History",
                      textAlign: TextAlign.center,
                      style: AppStyles.white_24_w400.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(width: 48.w), // balance back button
                ],
              ),
            ),

            // ── White Rounded Body with Tabs ─────────────────────────────────
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    SizedBox(height: 18.h),

                    // Segmented Tab Bar
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 20.w),
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F4),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        indicator: BoxDecoration(
                          color: AppStyles.primary,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: AppStyles.primary.withValues(alpha: 0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        indicatorSize: TabBarIndicatorSize.tab,
                        dividerColor: Colors.transparent,
                        labelColor: Colors.white,
                        unselectedLabelColor: AppStyles.normalText,
                        labelStyle: TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                        unselectedLabelStyle: TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        tabs: [
                          const Tab(text: "Recent Calls"),
                          Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text("Callbacks"),
                                if (_pendingCallbackCount > 0) ...[
                                  SizedBox(width: 6.w),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 6.w,
                                      vertical: 1.5.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.shade600,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '$_pendingCallbackCount',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 12.h),

                    // Tab Views (each independently scrollable)
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildRecentCallsTab(),
                          _buildCallbacksTab(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Tab 1: Recent Calls ────────────────────────────────────────────────────
  Widget _buildRecentCallsTab() {
    return BlocConsumer<CallHistoryBloc, CallHistoryState>(
      listener: (context, state) {
        if (state.isCompleted) {
          setState(() {
            _extraCalls.clear();
            _callsPage = 1;
            _hasMoreCalls = state.callHistoryModel?.hasMore ?? false;
          });
        }
      },
      builder: (context, state) {
        if (state.isLoading) {
          return Center(child: LoaderWidget());
        }

        final baseCalls = state.callHistoryModel?.data ?? [];
        final calls = [...baseCalls, ..._extraCalls];
        if (calls.isEmpty) {
          return RefreshIndicator(
            color: AppStyles.primary,
            onRefresh: _refreshCallHistory,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(height: 140.h),
                Icon(
                  Icons.call_outlined,
                  size: 48.sp,
                  color: Colors.grey.shade400,
                ),
                SizedBox(height: 12.h),
                Center(
                  child: Text(
                    "Call History Empty!",
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: AppStyles.normalText,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: AppStyles.primary,
          onRefresh: _refreshCallHistory,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20.w, 6.h, 20.w, 24.h),
            itemCount: calls.length + (_hasMoreCalls ? 1 : 0),
            separatorBuilder: (_, __) => Divider(
              color: AppStyles.textFieldBorderColor,
              thickness: 1,
              height: 1,
            ),
            itemBuilder: (context, index) {
              if (index == calls.length) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  child: Center(
                    child: _loadingMoreCalls
                        ? CircularProgressIndicator(color: AppStyles.primary)
                        : OutlinedButton(
                            onPressed: _loadMoreCalls,
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: AppStyles.primary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              'Show more',
                              style: TextStyle(
                                color: AppStyles.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                  ),
                );
              }
              final item = calls[index];
              final displayName = (item.callerName ?? '').trim().isEmpty
                  ? 'Unknown'
                  : item.callerName!;
              final isAccepted = item.callAction == "A";

              String dateStr = '';
              String timeStr = '';
              if (item.createdAt != null && item.createdAt!.isNotEmpty) {
                try {
                  dateStr = DateFormat('dd/MM/yyyy')
                      .format(DateTime.parse(item.createdAt!));
                  timeStr = formatTime(item.createdAt!);
                } catch (_) {}
              }

              return Dismissible(
                key: Key('${item.sId ?? displayName}_$index'),
                direction: DismissDirection.endToStart,
                onDismissed: (_) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("$displayName dismissed")),
                  );
                },
                background: Container(
                  color: AppStyles.red,
                  alignment: Alignment.centerRight,
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Text(
                    'Delete',
                    style: AppStyles.white_15_w500
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                child: ListTile(
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 4.w, vertical: 6.h),
                  leading: (item.visitorPhoto != null && item.visitorPhoto!.isNotEmpty)
                      ? GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => Dialog(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Image.network(
                                      '${APIConstants.imageUrl}${item.visitorPhoto}',
                                      fit: BoxFit.contain,
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Close'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          child: CircleAvatar(
                            radius: 23,
                            backgroundImage: NetworkImage(
                              '${APIConstants.imageUrl}${item.visitorPhoto}',
                            ),
                          ),
                        )
                      : CircleAvatar(
                          radius: 23,
                          backgroundColor: AppStyles.circle,
                          child: Text(
                            capitalizeFirstLetter(displayName),
                            style: AppStyles.black_17_w600.copyWith(
                              fontWeight: FontWeight.w500,
                              fontSize: 17.sp,
                            ),
                          ),
                        ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppStyles.black_17_w600.copyWith(
                            color: AppStyles.blue,
                            fontSize: 15.sp,
                          ),
                        ),
                      ),
                      if (item.roomNumber != null &&
                          item.roomNumber!.isNotEmpty)
                        Container(
                          margin: EdgeInsets.only(left: 6.w),
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppStyles.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Room ${item.roomNumber}',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  subtitle: Padding(
                    padding: EdgeInsets.only(top: 4.h),
                    child: Row(
                      children: [
                        Icon(
                          isAccepted
                              ? Icons.call_received_rounded
                              : Icons.call_missed_rounded,
                          color: isAccepted ? AppStyles.green : AppStyles.red,
                          size: 15.sp,
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          isAccepted ? 'Received' : 'Missed',
                          style: TextStyle(
                            fontFamily: 'Montserrat',
                            color: isAccepted ? AppStyles.green : AppStyles.red,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        dateStr,
                        style: AppStyles.greyColor_12_w500.copyWith(
                          color: AppStyles.normalText,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        timeStr,
                        style: AppStyles.greyColor_12_w500.copyWith(
                          color: AppStyles.normalText,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // ── Tab 2: Masked Callback Requests ────────────────────────────────────────
  Widget _buildCallbacksTab() {
    if (_callbacksLoading) {
      return Center(child: LoaderWidget());
    }

    if (_callbacks.isEmpty) {
      return RefreshIndicator(
        color: AppStyles.primary,
        onRefresh: _loadCallbacks,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: 120.h),
            Icon(
              Icons.phone_callback_outlined,
              size: 48.sp,
              color: Colors.grey.shade400,
            ),
            SizedBox(height: 12.h),
            Center(
              child: Text(
                "No Callback Requests",
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
            SizedBox(height: 6.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 40.w),
              child: Text(
                "When a visitor requests a callback after a missed call, it will appear here.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppStyles.normalText,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppStyles.primary,
      onRefresh: _loadCallbacks,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 6.h, 20.w, 24.h),
        itemCount: _callbacks.length + 1,
        itemBuilder: (context, index) {
          // Privacy banner at top
          if (index == 0) {
            return Container(
              margin: EdgeInsets.only(bottom: 12.h),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F7F5),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppStyles.primary.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    color: AppStyles.primary,
                    size: 16.sp,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      "Masked calling enabled — all callbacks are routed privately.",
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        color: AppStyles.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final item = _callbacks[index - 1];
          final isLoading = _initiatingCallbackId == item.id;
          final hasRoom =
              item.roomNumber != null && item.roomNumber!.isNotEmpty;
          // If hotel room has hotelName, display hotelName cleanly alongside the Room badge
          final callerLabel = hasRoom &&
                  item.hotelName != null &&
                  item.hotelName!.trim().isNotEmpty
              ? item.hotelName!.trim()
              : (item.callerName ?? '').trim().isEmpty
                  ? 'Visitor'
                  : item.callerName!;

          return Container(
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.all(14.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: item.canCallBack
                    ? AppStyles.primary.withValues(alpha: 0.3)
                    : Colors.grey.shade200,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: full width for avatar + caller name + Room badge (no truncation)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    (item.visitorPhoto != null && item.visitorPhoto!.isNotEmpty)
                        ? GestureDetector(
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (_) => Dialog(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Image.network(
                                        '${APIConstants.imageUrl}${item.visitorPhoto}',
                                        fit: BoxFit.contain,
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('Close'),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                            child: CircleAvatar(
                              radius: 20,
                              backgroundImage: NetworkImage(
                                '${APIConstants.imageUrl}${item.visitorPhoto}',
                              ),
                            ),
                          )
                        : CircleAvatar(
                            radius: 20,
                            backgroundColor: item.canCallBack
                                ? AppStyles.primary.withValues(alpha: 0.12)
                                : Colors.grey.shade100,
                            child: Icon(
                              Icons.phone_callback_rounded,
                              color: item.canCallBack
                                  ? AppStyles.primary
                                  : Colors.grey.shade500,
                              size: 19.sp,
                            ),
                          ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8.w,
                        runSpacing: 4.h,
                        children: [
                          Text(
                            callerLabel,
                            style: AppStyles.black_17_w600.copyWith(
                              color: AppStyles.blue,
                              fontSize: 15.sp,
                            ),
                          ),
                          if (hasRoom)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 2.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppStyles.primary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Room ${item.roomNumber}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 10.h),

                // Bottom row: Reason + Expiry on left, Call Back button / status on right
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (item.reason != null && item.reason!.isNotEmpty) ...[
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 3.h,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F6F5),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                item.reason!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize: 11.5.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            SizedBox(height: 6.h),
                          ],
                          Row(
                            children: [
                              Icon(
                                Icons.schedule,
                                size: 12.sp,
                                color: item.isExpired
                                    ? AppStyles.red
                                    : AppStyles.normalText,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                item.expiresInLabel,
                                style: TextStyle(
                                  color: item.isExpired
                                      ? AppStyles.red
                                      : AppStyles.normalText,
                                  fontSize: 11.sp,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 10.w),
                    if (item.canCallBack)
                      ElevatedButton.icon(
                        onPressed:
                            isLoading ? null : () => _handleCallBack(item),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppStyles.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 10.h,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: isLoading
                            ? SizedBox(
                                width: 14.w,
                                height: 14.w,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Icon(Icons.call, size: 15.sp),
                        label: Text(
                          isLoading ? 'Calling...' : 'Call Back',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: item.isExpired
                              ? Colors.grey.shade200
                              : Colors.green.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item.isExpired
                              ? 'Expired'
                              : item.status == 'initiating'
                                  ? 'Calling...'
                                  : 'Called Back',
                          style: TextStyle(
                            color: item.isExpired
                                ? Colors.grey.shade700
                                : AppStyles.green,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
