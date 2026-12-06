import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comsats_hero/models/Sections.dart';
import 'package:comsats_hero/theme/Colors.dart';
import 'package:comsats_hero/widgets/MySectionDropdown.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TimeTableScreen extends StatefulWidget {
  const TimeTableScreen({super.key});

  @override
  _TimeTableScreenState createState() => _TimeTableScreenState();
}

class _TimeTableScreenState extends State<TimeTableScreen> {
  String? selectedSection; // Variable for selected section
  String loadingMessage = "Select a section and press search.";
  List<Map<String, dynamic>> examTimings = []; // To store exam timings

  StreamSubscription<DocumentSnapshot>? _timingsSub;

  @override
  void dispose() {
    _timingsSub?.cancel();
    super.dispose();
  }

  String _formatDate(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final mm = d.minute.toString().padLeft(2, '0');
    return '${d.day} ${months[d.month - 1]} ${d.year}, ${d.hour}:$mm';
  }

  void _fetchExamTimings() async {
    final List<ConnectivityResult> connectivityResult = await (Connectivity().checkConnectivity());

    if (!mounted) return;

    if (connectivityResult.contains(ConnectivityResult.none)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No internet connection. Please check your connection and try again.')),
      );
    } else {
      if (selectedSection != null) {
        Stream<DocumentSnapshot> resultStream = Sections.getExamTimings(selectedSection!);

        await _timingsSub?.cancel();
        _timingsSub = resultStream.listen((DocumentSnapshot snapshot) {
          if (!mounted) return;
          final data = snapshot.data() as Map<String, dynamic>?;
          final List<dynamic> examData = (data?['exam_data'] as List<dynamic>?) ?? [];
          setState(() {
            examTimings = examData.map((item) => item as Map<String, dynamic>).toList();
            if (examTimings.isEmpty) {
              loadingMessage = "No exam timings found. Please try another section.";
            }
          });
        }, onError: (e) {
          if (!mounted) return;
          setState(() => loadingMessage = "Couldn't load exam timings. Please try again.");
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a section.')),
        );
      }
    }
  }

  void setSection(String? section) {
    setState(() {
      selectedSection = section;
    });
  }


  @override
  Widget build(BuildContext context) {
    final myColors = Provider.of<MyColors>(context);

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(6.0.sp), // Reduced padding for more compact layout
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 8.h),
            const Text(
              'Search Exam Timings',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold), // Smaller font size
            ),
            SizedBox(height: 8.h), // Reduced height
            FutureBuilder(future: Sections.getLastTimeUpdated(), builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
              return const Text("Last updated: ...");
            }
            final lastUpdated = snapshot.data?.data()?['lastUpdated'];
            if (snapshot.hasError || lastUpdated is! Timestamp) {
              return const SizedBox.shrink();
            }
            return Text("Last updated: ${_formatDate(lastUpdated.toDate().toLocal())}");
            },),
            SizedBox(height: 8.h),
            SectionDropdown(setSection: setSection), // Dropdown for selecting section
            SizedBox(height: 8.h),
            ElevatedButton(
              onPressed: _fetchExamTimings,
              child: Text('Search', style: TextStyle(color: myColors.textColorLight, fontSize: 12.sp)),
              style: ElevatedButton.styleFrom(
                backgroundColor: myColors.primaryColorLight,
                padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w), // Reduced padding inside button
              ),
            ),
            SizedBox(height: 8.h),
            Expanded(
              child: examTimings.isEmpty
                  ? Center(child: Text(loadingMessage, style: TextStyle(fontSize: 12.sp))) // Smaller text for message
                  : ListView.builder(
                      itemCount: examTimings.length,
                      itemBuilder: (context, index) => _buildExamTimingCard(examTimings[index]),
                    ),
            ),
          ],
        ),
      ),
      backgroundColor: myColors.backgroundColor,
    );
  }

  Widget _buildExamTimingCard(Map<String, dynamic> timing) {
    return Card(
      elevation: 1, // Reduced shadow for an even cleaner look
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4.r), // Smaller rounded corners
      ),
      margin: EdgeInsets.symmetric(vertical: 4.h), // Less vertical space between cards
      child: Padding(
        padding: EdgeInsets.all(8.sp), // Smaller padding inside cards
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              timing['Faculty Member'] != null && timing['Faculty Member'].toString().length > 3
                  ? timing['Faculty Member'].toString() == "A Pre" ?  "Pre Calculus..." :timing['Faculty Member'].toString().substring(2, timing['Faculty Member'].toString().length - 2) + "..."
                  : "Invalid Faculty Data",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.sp), // Smaller font size
            ),
            SizedBox(height: 4.h),
            Text(
              'Date: ${timing['Date']}',
              style: TextStyle(fontSize: 10.sp), // Smaller font size
            ),
            SizedBox(height: 2.h),
            Text(
              'Time: ${timing['Time']}',
              style: TextStyle(fontSize: 10.sp), // Smaller font size
            ),
            SizedBox(height: 2.h),

            Text(
              'Room: ${timing['Room #']}',
              style: TextStyle(fontSize: 10.sp), // Smaller font size
            ),
          ],
        ),
      ),
    );
  }
}
