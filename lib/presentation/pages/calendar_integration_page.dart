// Presentation Layer - Calendar Integration

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_flow/domain/entities.dart';
import 'package:habit_flow/domain/use_cases.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/googleapis.dart';

class CalendarIntegrationPage extends ConsumerStatefulWidget {
  @override
  ConsumerState<CalendarIntegrationPage> createState() => CalendarIntegrationPageState();
}

class CalendarIntegrationPageState extends ConsumerState<CalendarIntegrationPage> {
  late GoogleSignInAccount _googleAccount;
  late GoogleApiClient _googleApiClient;

  @override
  void initState() {
    super.initState();
    _googleAccount = GoogleSignIn().currentUser!;
    _googleApiClient = GoogleApiClient(
      initializationOptions: GoogleApiClientInitializationOptions(
        scopes: [
          'https://www.googleapis.com/auth/calendar.readonly',
          'https://www.googleapis.com/auth/calendar.events',
        ],
      ),
      clientId: 'YOUR_GOOGLE_CLIENT_ID',
    );
    _googleApiClient.connect();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Calendar Integration'),
      ),
      body: FutureBuilder(
        future: fetchCalendarEvents(_googleApiClient),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) => CalendarEventCard(event: snapshot.data![index]),
            );
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          return CircularProgressIndicator();
        })
    );
  }

  Future<List<CalendarEvent>> fetchCalendarEvents(GoogleApiClient client) async {
    final events = await client.calendar.events.list('primary');
    return events.items.map((e) => CalendarEvent.fromApi(e)).toList();
  }
}

// CalendarEventCard widget implementation would go here