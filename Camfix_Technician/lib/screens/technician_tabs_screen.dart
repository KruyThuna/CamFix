import 'package:flutter/material.dart';

/// Five-tab technician interface, using reference sample activity for now.
/// This screen makes no API requests, so it also works as an offline preview.
class TechnicianTabsScreen extends StatefulWidget {
  const TechnicianTabsScreen({super.key});

  @override
  State<TechnicianTabsScreen> createState() => _TechnicianTabsScreenState();
}

class _TechnicianTabsScreenState extends State<TechnicianTabsScreen> {
  static const _blue = Color(0xFF4164F4);
  static const _ink = Color(0xFF182238);
  static const _muted = Color(0xFF81899A);
  static const _canvas = Color(0xFFF4F6FA);
  static const _line = Color(0xFFE9ECF2);

  int _tab = 0;
  bool _available = true;
  DateTime _selectedDay = DateTime(2023, 12, 5);
  final Set<String> _selectedServices = {
    'Installation', 'Repair', 'Cleaning', 'Pipe repair', 'Water leaks', 'Oil change'
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _canvas,
      body: SafeArea(
        child: IndexedStack(
          index: _tab,
          children: [
            _homePage(),
            _servicePage(),
            _bookingPage(),
            _chatPage(),
            _profilePage(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        height: 72,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFEAF0FF),
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.handyman_outlined), selectedIcon: Icon(Icons.handyman), label: 'Service'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Booking'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _page({required String eyebrow, required String title, required String subtitle, required List<Widget> children}) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        _appHeader(),
        const SizedBox(height: 24),
        Text(eyebrow.toUpperCase(), style: const TextStyle(color: _blue, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.1)),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(color: _ink, fontSize: 26, fontWeight: FontWeight.w800, height: 1.12)),
        const SizedBox(height: 7),
        Text(subtitle, style: const TextStyle(color: _muted, fontSize: 14, height: 1.35)),
        const SizedBox(height: 20),
        ...children,
      ],
    );
  }

  Widget _appHeader() => Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: _blue, borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.build_outlined, color: Colors.white, size: 21),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('CamFix', style: TextStyle(color: _ink, fontWeight: FontWeight.w800, fontSize: 17)),
              SizedBox(height: 2),
              Text('Technician portal', style: TextStyle(color: _muted, fontSize: 12)),
            ]),
          ),
          IconButton.filledTonal(
            onPressed: () {},
            style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: _ink),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
      );

  Widget _card(Widget child, {EdgeInsets padding = const EdgeInsets.all(16)}) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _line),
        ),
        child: child,
      );

  Widget _sectionTitle(String title, {String? action}) => Row(
        children: [
          Expanded(child: Text(title, style: const TextStyle(color: _ink, fontSize: 16, fontWeight: FontWeight.w800))),
          if (action != null) Text(action, style: const TextStyle(color: _blue, fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      );

  Widget _homePage() => _page(
        eyebrow: 'Your workspace',
        title: 'Good morning, Dara',
        subtitle: 'Here’s what’s happening with your services today.',
        children: [
          _card(
            Row(children: [
              Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFFE5F7EE), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.sensors, color: Color(0xFF26985C))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Available for jobs', style: TextStyle(color: _ink, fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 3),
                Text(_available ? 'Customers can send you requests' : 'You are not taking new jobs', style: const TextStyle(color: _muted, fontSize: 12)),
              ])),
              Switch(value: _available, activeTrackColor: const Color(0xFF25975B), onChanged: (value) => setState(() => _available = value)),
            ]),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _metric("Today's earnings", '\$85.50')),
            const SizedBox(width: 8),
            Expanded(child: _metric('Jobs', '4')),
            const SizedBox(width: 8),
            Expanded(child: _metric('Rating', '5.0 ★')),
          ]),
          const SizedBox(height: 22),
          _sectionTitle('Current job', action: 'View booking'),
          const SizedBox(height: 10),
          _card(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _jobSummary(Icons.water_drop_outlined, 'Water leak repair', 'Sample customer · BKK 1, Phnom Penh', 'In progress'),
            const SizedBox(height: 13),
            SizedBox(height: 44, child: FilledButton(onPressed: () => setState(() => _tab = 2), style: FilledButton.styleFrom(backgroundColor: _blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: const Text('Open job details', style: TextStyle(fontWeight: FontWeight.w700)))),
          ])),
          const SizedBox(height: 22),
          _sectionTitle('Coming up', action: 'See schedule'),
          const SizedBox(height: 10),
          _card(_jobSummary(Icons.ac_unit, 'Air conditioning - Cleaning', 'Today, 10:30 AM - Sen Sok', null)),
        ],
      );

  Widget _metric(String label, String value) => _card(
        Column(children: [
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 11)),
          const SizedBox(height: 7),
          Text(value, style: const TextStyle(color: _ink, fontSize: 17, fontWeight: FontWeight.w800)),
        ]),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 13),
      );

  Widget _jobSummary(IconData icon, String title, String detail, String? status) => Row(children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFFEEF2FF), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: _blue, size: 20)),
        const SizedBox(width: 11),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 11)),
        ])),
        if (status != null) ...[
          const SizedBox(width: 6),
          _pill(status, const Color(0xFFE6F7EE), const Color(0xFF258C55)),
        ],
      ]);

  Widget _pill(String text, Color background, Color foreground) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(30)),
        child: Text(text, style: TextStyle(color: foreground, fontSize: 11, fontWeight: FontWeight.w700)),
      );

  Widget _servicePage() => _page(
        eyebrow: 'Your technician profile',
        title: 'My services',
        subtitle: 'Choose which services customers can request from you.',
        children: [
          _serviceCard(Icons.ac_unit, 'Air Conditioning', const ['Installation', 'Repair', 'Cleaning'], true),
          const SizedBox(height: 12),
          _serviceCard(Icons.water_drop_outlined, 'Plumbing', const ['Pipe repair', 'Water leaks', 'Sink install'], true),
          const SizedBox(height: 12),
          _serviceCard(Icons.two_wheeler_outlined, 'Motorcycle Repair', const ['Engine repair', 'Oil change', 'Tire repair'], false),
          const SizedBox(height: 12),
          _card(const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Service availability', style: TextStyle(color: _ink, fontWeight: FontWeight.w800)),
            SizedBox(height: 5),
            Text('Enabled services appear on your profile for customers to find.', style: TextStyle(color: _muted, fontSize: 12, height: 1.35)),
          ])),
        ],
      );

  Widget _serviceCard(IconData icon, String title, List<String> services, bool active) => _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          _iconTile(icon),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: const TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w800))),
          _pill(active ? 'On profile' : 'Choose services', active ? const Color(0xFFE6F7EE) : const Color(0xFFEEF2FF), active ? const Color(0xFF258C55) : _blue),
        ]),
        const SizedBox(height: 10),
        Wrap(spacing: 7, runSpacing: 7, children: services.map((service) {
          final selected = _selectedServices.contains(service);
          return FilterChip(
            label: Text(service),
            selected: selected,
            showCheckmark: false,
            onSelected: (value) => setState(() => value ? _selectedServices.add(service) : _selectedServices.remove(service)),
            labelStyle: TextStyle(color: selected ? _blue : _muted, fontSize: 11, fontWeight: FontWeight.w600),
            backgroundColor: Colors.white,
            selectedColor: const Color(0xFFEEF2FF),
            side: BorderSide(color: selected ? _blue.withValues(alpha: 0.6) : _line),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 2),
          );
        }).toList()),
      ]));

  Widget _iconTile(IconData icon) => Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFFEEF2FF), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: _blue, size: 19));

  Widget _bookingPage() => _page(
        eyebrow: 'Your schedule',
        title: 'Booking',
        subtitle: 'Review upcoming jobs and appointment details.',
        children: [
          _card(Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: List.generate(5, (index) {
            final day = DateTime(2023, 12, 4 + index);
            final selected = day.day == _selectedDay.day;
            return InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => setState(() => _selectedDay = day),
              child: Container(width: 55, padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(color: selected ? _blue : Colors.transparent, borderRadius: BorderRadius.circular(13)), child: Column(children: [
                Text(['MON','TUE','WED','THU','FRI'][index], style: TextStyle(color: selected ? Colors.white70 : _muted, fontSize: 10, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('${day.day.toString().padLeft(2, '0')}', style: TextStyle(color: selected ? Colors.white : _ink, fontWeight: FontWeight.w800, fontSize: 17)),
              ])),
            );
          }))),
          const SizedBox(height: 18),
          _sectionTitle('${['Monday','Tuesday','Wednesday','Thursday','Friday'][_selectedDay.weekday - 1]}, December ${_selectedDay.day}', action: '2 jobs'),
          const SizedBox(height: 10),
          _bookingCard('9:30 AM', Icons.water_drop_outlined, 'Water leak repair', 'Sample customer · BKK 1', 'In progress', const Color(0xFFE6F7EE), const Color(0xFF258C55)),
          const SizedBox(height: 10),
          _bookingCard('1:00 PM', Icons.ac_unit, 'AC cleaning', 'Sample customer · Sen Sok', 'Confirmed', const Color(0xFFEEF2FF), _blue),
          const SizedBox(height: 22),
          _sectionTitle('Later this week', action: 'View calendar'),
          const SizedBox(height: 10),
          _card(_jobSummary(Icons.two_wheeler_outlined, 'Motorcycle oil change', 'Thursday, 10:00 AM · Phnom Penh', null)),
        ],
      );

  Widget _bookingCard(String time, IconData icon, String title, String customer, String status, Color bg, Color fg) => _card(Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 58, child: Text(time, style: const TextStyle(color: _muted, fontSize: 11, height: 1.35))),
        _iconTile(icon),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w800)),
          const SizedBox(height: 3),
          Text(customer, style: const TextStyle(color: _muted, fontSize: 11)),
          const SizedBox(height: 8),
          Align(alignment: Alignment.centerLeft, child: _pill(status, bg, fg)),
        ])),
      ]));

  Widget _chatPage() => _page(
        eyebrow: 'Customer messages',
        title: 'Chat',
        subtitle: 'Keep customers updated about their service.',
        children: [
          _card(Column(children: [
            _message('SC', 'Sample customer', 'Could you arrive around 10 AM?', '9:16'),
            const Divider(height: 22, color: _line),
            _message('VT', 'Sample customer', 'I confirmed the booking. Thank you!', 'Yesterday'),
            const Divider(height: 22, color: _line),
            _message('MR', 'Sample customer', 'I sent a photo of the water leak.', 'Mon'),
          ])),
          const SizedBox(height: 12),
          _card(Row(children: [
            _iconTile(Icons.verified_user_outlined),
            const SizedBox(width: 10),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Keep chats in CamFix', style: TextStyle(color: _ink, fontWeight: FontWeight.w800, fontSize: 13)),
              SizedBox(height: 3),
              Text('Service details stay together with each booking.', style: TextStyle(color: _muted, fontSize: 11)),
            ])),
          ])),
        ],
      );

  Widget _message(String initials, String name, String message, String time) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          CircleAvatar(radius: 21, backgroundColor: const Color(0xFFEEF2FF), child: Text(initials, style: const TextStyle(color: _blue, fontWeight: FontWeight.w800, fontSize: 12))),
          const SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: const TextStyle(color: _ink, fontSize: 13, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(message, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 11)),
          ])),
          const SizedBox(width: 5),
          Text(time, style: const TextStyle(color: _muted, fontSize: 10)),
        ]),
      );

  Widget _profilePage() => _page(
        eyebrow: 'Your account',
        title: 'Profile',
        subtitle: 'Manage your technician details and preferences.',
        children: [
          _card(Column(children: [
            const CircleAvatar(radius: 31, backgroundColor: _blue, child: Text('DK', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 19))),
            const SizedBox(height: 11),
            const Text('Dara Kim', style: TextStyle(color: _ink, fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 5),
            const Text('Technician · Sen Sok, Phnom Penh', style: TextStyle(color: _muted, fontSize: 12)),
            const SizedBox(height: 12),
            _pill(_available ? 'Available' : 'Unavailable', const Color(0xFFE6F7EE), const Color(0xFF258C55)),
          ])),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _metric('Rating', '5.0 ★')),
            const SizedBox(width: 8),
            Expanded(child: _metric('Jobs done', '28')),
            const SizedBox(width: 8),
            Expanded(child: _metric('Reviews', '18')),
          ]),
          const SizedBox(height: 12),
          _card(Column(children: [
            _profileRow(Icons.place_outlined, 'Service area'),
            const Divider(height: 1, color: _line),
            _profileRow(Icons.account_balance_wallet_outlined, 'Payout details'),
            const Divider(height: 1, color: _line),
            _profileRow(Icons.notifications_none, 'Notifications'),
            const Divider(height: 1, color: _line),
            _profileRow(Icons.support_agent, 'Help & support'),
          ]), padding: const EdgeInsets.symmetric(horizontal: 14)),
        ],
      );

  Widget _profileRow(IconData icon, String title) => ListTile(
        contentPadding: EdgeInsets.zero,
        visualDensity: const VisualDensity(vertical: -1),
        leading: Icon(icon, color: _ink, size: 20),
        title: Text(title, style: const TextStyle(color: _ink, fontSize: 13, fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right, color: _muted, size: 20),
        onTap: () {},
      );
}
