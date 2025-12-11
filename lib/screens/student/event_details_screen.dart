import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/event.dart';
import '../../models/user.dart';
import '../../providers/event_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/payment_service.dart';

class EventDetailsScreen extends StatefulWidget {
  final Event event;

  const EventDetailsScreen({super.key, required this.event});

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  bool _isLoading = false;
  bool _isRegistered = false;
  StudentRole? _selectedRole;
  int _playerCount = 0;
  int _audienceCount = 0;

  @override
  void initState() {
    super.initState();
    _checkRegistration();
    _loadCounts();
  }

  Future<void> _checkRegistration() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    if (user == null) return;

    final eventProvider = Provider.of<EventProvider>(context, listen: false);
    final registrations = await eventProvider.getEventRegistrations(widget.event.id);
    
    try {
      final userRegistration = registrations.firstWhere(
        (r) => r.userId == user.id,
      );
      if (mounted) {
        setState(() {
          _isRegistered = true;
          _selectedRole = userRegistration.role;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isRegistered = false;
        });
      }
    }
  }

  Future<void> _loadCounts() async {
    final eventProvider = Provider.of<EventProvider>(context, listen: false);
    final playerCount = await eventProvider.getPlayerCount(widget.event.id);
    final audienceCount = await eventProvider.getAudienceCount(widget.event.id);
    
    if (mounted) {
      setState(() {
        _playerCount = playerCount;
        _audienceCount = audienceCount;
      });
    }
  }

  Future<void> _registerForEvent() async {
    if (_selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a role (Player or Audience)'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    if (user == null) return;

    // Check capacity
    if (_selectedRole == StudentRole.player && _playerCount >= widget.event.maxPlayers) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Player capacity is full'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedRole == StudentRole.audience && _audienceCount >= widget.event.maxAudience) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Audience capacity is full'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final amount = _selectedRole == StudentRole.player
        ? widget.event.playerFee
        : widget.event.audienceFee;

    // Process payment
    final paymentService = PaymentService();
    final paymentSuccess = await paymentService.processPayment(
      eventId: widget.event.id,
      userId: user.id,
      amount: amount,
    );

    if (!paymentSuccess) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payment failed. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Register for event
    final eventProvider = Provider.of<EventProvider>(context, listen: false);
    final success = await eventProvider.registerForEvent(
      eventId: widget.event.id,
      userId: user.id,
      userName: user.name,
      role: _selectedRole!,
      amountPaid: amount,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
      });

      if (success) {
        setState(() {
          _isRegistered = true;
        });
        await _loadCounts();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Successfully registered as ${_selectedRole == StudentRole.player ? 'Player' : 'Audience'}!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registration failed. You may already be registered.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Event Image
            if (widget.event.imageUrl != null && widget.event.imageUrl!.isNotEmpty)
              Container(
                height: 250,
                width: double.infinity,
                child: Image.network(
                  widget.event.imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[300],
                      child: const Center(
                        child: Icon(Icons.broken_image, size: 64, color: Colors.grey),
                      ),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: Colors.grey[200],
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                        ),
                      ),
                    );
                  },
                ),
              ),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.primary.withOpacity(0.7),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.event.title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Colors.white70, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        widget.event.formattedDateTime,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.white70, size: 18),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          widget.event.location,
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Description',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.event.description,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Registration Fees',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Card(
                          color: Colors.blue[50],
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                const Icon(Icons.sports_soccer,
                                    color: Colors.blue, size: 32),
                                const SizedBox(height: 8),
                                Text(
                                  'Player',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  '\$${widget.event.playerFee.toStringAsFixed(2)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$_playerCount/${widget.event.maxPlayers} registered',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Card(
                          color: Colors.orange[50],
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                const Icon(Icons.people,
                                    color: Colors.orange, size: 32),
                                const SizedBox(height: 8),
                                Text(
                                  'Audience',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  '\$${widget.event.audienceFee.toStringAsFixed(2)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.orange,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$_audienceCount/${widget.event.maxAudience} registered',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!_isRegistered) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Select Your Role',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Player'),
                            selected: _selectedRole == StudentRole.player,
                            onSelected: (selected) {
                              setState(() {
                                _selectedRole = selected
                                    ? StudentRole.player
                                    : null;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Audience'),
                            selected: _selectedRole == StudentRole.audience,
                            onSelected: (selected) {
                              setState(() {
                                _selectedRole = selected
                                    ? StudentRole.audience
                                    : null;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _registerForEvent,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Register & Pay \$${(_selectedRole == StudentRole.player ? widget.event.playerFee : widget.event.audienceFee).toStringAsFixed(2)}',
                            ),
                    ),
                  ] else ...[
                    const SizedBox(height: 24),
                    Card(
                      color: Colors.green[50],
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle,
                                color: Colors.green, size: 32),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'You are registered!',
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  Text(
                                    'Role: ${_selectedRole == StudentRole.player ? 'Player' : 'Audience'}',
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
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
    );
  }
}

