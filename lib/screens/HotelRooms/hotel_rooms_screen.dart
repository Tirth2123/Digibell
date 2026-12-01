import 'package:Digibells/api_client/api_constans.dart';
import 'package:Digibells/app_screens/app_screens.dart';
import 'package:Digibells/utils/alert_utils.dart';
import 'package:Digibells/utils/app_styles.dart';
import 'package:Digibells/widgets/loader_widget.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

class HotelRoomsScreen extends StatefulWidget {
  final String parentQrId;
  final String hotelName;
  final String? hotelContactNumber;

  const HotelRoomsScreen({
    super.key,
    required this.parentQrId,
    required this.hotelName,
    this.hotelContactNumber,
  });

  @override
  State<HotelRoomsScreen> createState() => _HotelRoomsScreenState();
}

class _HotelRoomsScreenState extends State<HotelRoomsScreen> {
  final _dio = GetIt.I<Dio>();
  List<Map<String, dynamic>> _rooms = [];
  bool _loading = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _fetchRooms();
  }

  Future<void> _fetchRooms() async {
    if (mounted) setState(() => _loading = true);
    try {
      final res = await _dio.get(APIConstants.hotelRooms(widget.parentQrId));
      final list = (res.data?['data'] as List?) ?? [];
      if (!mounted) return;
      setState(() {
        _rooms = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      AlertUtils.showToast('Failed to load rooms');
    }
  }

  Future<void> _showAddRoomsDialog() async {
    String mode = 'range'; // 'single' | 'range' | 'custom'
    final singleCtrl = TextEditingController();
    final startCtrl = TextEditingController(text: '1');
    final endCtrl = TextEditingController(text: '10');
    final prefixCtrl = TextEditingController();
    final customCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Hotel Rooms'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6.w,
                  children: [
                    ChoiceChip(
                      label: const Text('Range'),
                      selected: mode == 'range',
                      onSelected: (_) => setDialogState(() => mode = 'range'),
                    ),
                    ChoiceChip(
                      label: const Text('Custom List'),
                      selected: mode == 'custom',
                      onSelected: (_) => setDialogState(() => mode = 'custom'),
                    ),
                    ChoiceChip(
                      label: const Text('Single'),
                      selected: mode == 'single',
                      onSelected: (_) => setDialogState(() => mode = 'single'),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                if (mode == 'single')
                  TextField(
                    controller: singleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Room Name / Number',
                      hintText: 'e.g. 101 or Deluxe Suite',
                      border: OutlineInputBorder(),
                    ),
                  ),
                if (mode == 'range') ...[
                  TextField(
                    controller: prefixCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Prefix (optional)',
                      hintText: 'e.g. A- or Floor1-',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: startCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Start No.',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: TextField(
                          controller: endCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'End No.',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (mode == 'custom')
                  TextField(
                    controller: customCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Room Names (comma separated)',
                      hintText: 'e.g. 101, 102, Deluxe-1, Suite-A',
                      border: OutlineInputBorder(),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppStyles.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                Map<String, dynamic> body = {
                  'parentQrId': widget.parentQrId,
                  'hotelName': widget.hotelName,
                  if (widget.hotelContactNumber != null)
                    'hotelContactNumber': widget.hotelContactNumber,
                };

                if (mode == 'single') {
                  if (singleCtrl.text.trim().isEmpty) {
                    AlertUtils.showToast('Enter room name/number');
                    return;
                  }
                  body['rooms'] = [singleCtrl.text.trim()];
                } else if (mode == 'range') {
                  final s = int.tryParse(startCtrl.text.trim());
                  final e = int.tryParse(endCtrl.text.trim());
                  if (s == null || e == null || s > e || (e - s) > 100) {
                    AlertUtils.showToast('Enter valid range (max 100)');
                    return;
                  }
                  body['startRoom'] = s;
                  body['endRoom'] = e;
                  body['prefix'] = prefixCtrl.text.trim();
                } else {
                  final list = customCtrl.text
                      .split(',')
                      .map((e) => e.trim())
                      .where((e) => e.isNotEmpty)
                      .toList();
                  if (list.isEmpty) {
                    AlertUtils.showToast('Enter at least one room');
                    return;
                  }
                  body['rooms'] = list;
                }

                Navigator.pop(ctx);
                await _createRooms(body);
              },
              child: const Text('Generate'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createRooms(Map<String, dynamic> body) async {
    setState(() => _submitting = true);
    try {
      await _dio.post(APIConstants.bulkGenerateHotelRooms, data: body);
      AlertUtils.showToast('Room QRs generated');
      await _fetchRooms();
    } on DioError catch (e) {
      AlertUtils.showToast(
        e.response?.data?['message']?.toString() ?? 'Failed to generate rooms',
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _showRenameDialog(Map<String, dynamic> room) async {
    final ctrl = TextEditingController(text: room['roomNumber']?.toString() ?? '');
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename Room'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Room Number / Name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppStyles.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final next = ctrl.text.trim();
              if (next.isEmpty) return;
              Navigator.pop(ctx);
              try {
                await _dio.put(
                  APIConstants.updateHotelRoom(room['_id'].toString()),
                  data: {'roomNumber': next},
                );
                AlertUtils.showToast('Room updated');
                await _fetchRooms();
              } catch (_) {
                AlertUtils.showToast('Failed to update room');
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteRoom(Map<String, dynamic> room) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Room'),
        content: Text('Delete Room ${room['roomNumber']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete', style: TextStyle(color: AppStyles.red)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await _dio.delete(APIConstants.deleteHotelRoom(room['_id'].toString()));
      AlertUtils.showToast('Room deleted');
      await _fetchRooms();
    } catch (_) {
      AlertUtils.showToast('Failed to delete room');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.primary,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppStyles.primary,
        foregroundColor: Colors.white,
        onPressed: _submitting ? null : _showAddRoomsDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Rooms'),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 14.h),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context, true),
                    icon: Icon(Icons.arrow_back, color: AppStyles.white),
                  ),
                  Expanded(
                    child: Text(
                      '${widget.hotelName} - Rooms',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.white_24_w400.copyWith(
                        fontSize: 19.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(width: 48.w),
                ],
              ),
            ),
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
                child: _loading || _submitting
                    ? Center(child: LoaderWidget())
                    : _rooms.isEmpty
                        ? Center(
                            child: Padding(
                              padding: EdgeInsets.all(24.w),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.meeting_room_outlined,
                                    size: 52.sp,
                                    color: Colors.grey.shade400,
                                  ),
                                  SizedBox(height: 12.h),
                                  Text(
                                    'No rooms added yet',
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 6.h),
                                  Text(
                                    'Tap "Add Rooms" below to generate unique QRs for each room.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: AppStyles.normalText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            color: AppStyles.primary,
                            onRefresh: _fetchRooms,
                            child: ListView.separated(
                              padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 90.h),
                              itemCount: _rooms.length,
                              separatorBuilder: (_, __) => SizedBox(height: 10.h),
                              itemBuilder: (context, index) {
                                final room = _rooms[index];
                                final roomNo = room['roomNumber']?.toString() ?? '-';
                                return Container(
                                  padding: EdgeInsets.all(12.w),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: AppStyles.bordercolor),
                                  ),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor:
                                            AppStyles.primary.withValues(alpha: 0.12),
                                        child: Icon(
                                          Icons.meeting_room_rounded,
                                          color: AppStyles.primary,
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Room $roomNo',
                                              style: AppStyles.black_17_w600.copyWith(
                                                fontSize: 15.sp,
                                              ),
                                            ),
                                            SizedBox(height: 2.h),
                                            Text(
                                              widget.hotelName,
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                color: AppStyles.normalText,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'View QR',
                                        icon: Icon(
                                          Icons.qr_code_2,
                                          color: AppStyles.primary,
                                        ),
                                        onPressed: () {
                                          Navigator.pushNamed(
                                            context,
                                            AppScreens.viewQRCodeScreen,
                                            arguments: {
                                              'qrCode': room['qrImage']?.toString() ?? '',
                                              'id': room['_id']?.toString() ?? '',
                                            },
                                          );
                                        },
                                      ),
                                      IconButton(
                                        tooltip: 'Rename Room',
                                        icon: const Icon(Icons.edit_outlined),
                                        onPressed: () => _showRenameDialog(room),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete Room',
                                        icon: Icon(
                                          Icons.delete_outline,
                                          color: AppStyles.red,
                                        ),
                                        onPressed: () => _deleteRoom(room),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
