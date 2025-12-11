import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/event_provider.dart';
import '../../models/event.dart';
import '../../models/event_registration.dart';
import '../../models/user.dart';

class ManageEventsScreen extends StatefulWidget {
  final Event? selectedEvent;

  const ManageEventsScreen({super.key, this.selectedEvent});

  @override
  State<ManageEventsScreen> createState() => _ManageEventsScreenState();
}

class _ManageEventsScreenState extends State<ManageEventsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EventProvider>(context, listen: false).loadEvents();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Manage Events'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'All'),
              Tab(text: 'Upcoming'),
              Tab(text: 'Past'),
            ],
          ),
        ),
        body: Consumer<EventProvider>(
          builder: (context, eventProvider, _) {
            if (eventProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return TabBarView(
              children: [
                _buildEventList(eventProvider.events, eventProvider),
                _buildEventList(
                  eventProvider.events
                      .where((e) =>
                          e.status == EventStatus.upcoming &&
                          e.dateTime.isAfter(DateTime.now()))
                      .toList(),
                  eventProvider,
                ),
                _buildEventList(
                  eventProvider.events
                      .where((e) =>
                          e.status == EventStatus.completed ||
                          e.dateTime.isBefore(DateTime.now()))
                      .toList(),
                  eventProvider,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildEventList(List<Event> events, EventProvider eventProvider) {
    if (events.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No events found',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ExpansionTile(
            leading: Icon(
              Icons.event,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: Text(event.title),
            subtitle: Text(event.formattedDateTime),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Description',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(event.description),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 16),
                        const SizedBox(width: 4),
                        Text(event.location),
                      ],
                    ),
                    const SizedBox(height: 16),
                    StreamBuilder<List<EventRegistration>>(
                      stream: eventProvider.getEventRegistrationsStream(event.id),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const CircularProgressIndicator();
                        }
                        final registrations = snapshot.data ?? [];
                        final playerCount = registrations
                            .where((r) => r.role == StudentRole.player)
                            .length;
                        final audienceCount = registrations
                            .where((r) => r.role == StudentRole.audience)
                            .length;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Registrations',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Chip(
                                  label: Text(
                                      'Players: $playerCount/${event.maxPlayers}'),
                                  backgroundColor: Colors.blue[100],
                                ),
                                const SizedBox(width: 8),
                                Chip(
                                  label: Text(
                                      'Audience: $audienceCount/${event.maxAudience}'),
                                  backgroundColor: Colors.orange[100],
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Fees: Players \$${event.playerFee.toStringAsFixed(2)} | Audience \$${event.audienceFee.toStringAsFixed(2)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            _showRegistrations(context, event.id, eventProvider);
                          },
                          icon: const Icon(Icons.list),
                          label: const Text('View Registrations'),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: () {
                            _confirmDelete(context, event.id, eventProvider);
                          },
                          icon: const Icon(Icons.delete, color: Colors.red),
                          label: const Text(
                            'Delete',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showRegistrations(
      BuildContext context, String eventId, EventProvider eventProvider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StreamBuilder<List<EventRegistration>>(
        stream: eventProvider.getEventRegistrationsStream(eventId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final registrations = snapshot.data ?? [];
          return DraggableScrollableSheet(
            initialChildSize: 0.7,
            minChildSize: 0.5,
            maxChildSize: 0.9,
            builder: (context, scrollController) => Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Event Registrations (${registrations.length})',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Expanded(
                  child: registrations.isEmpty
                      ? Center(
                          child: Text(
                            'No registrations yet',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        )
                      : ListView.builder(
                          controller: scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount: registrations.length,
                          itemBuilder: (context, index) {
                            final reg = registrations[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: reg.role == StudentRole.player
                                      ? Colors.blue
                                      : Colors.orange,
                                  child: Icon(
                                    reg.role == StudentRole.player
                                        ? Icons.sports_soccer
                                        : Icons.people,
                                    color: Colors.white,
                                  ),
                                ),
                                title: Text(reg.userName),
                                subtitle: Text(
                                  reg.role == StudentRole.player
                                      ? 'Player'
                                      : 'Audience',
                                ),
                                trailing: Text(
                                  '\$${reg.amountPaid.toStringAsFixed(2)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, String eventId, EventProvider eventProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Event'),
        content: const Text(
          'Are you sure you want to delete this event? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final success = await eventProvider.deleteEvent(eventId);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success
                        ? 'Event deleted successfully'
                        : 'Failed to delete event'),
                    backgroundColor:
                        success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

