
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenHistory;

  const HomeScreen({
    super.key,
    required this.onOpenHistory,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'FoG Monitor',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 18),
            child: CircleAvatar(
              backgroundColor: AppColors.cyan,
              child: Text(
                'M',
                style: TextStyle(
                  color: AppColors.background,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          children: [
            const Text(
              'Good evening!',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Here is your movement overview.',
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 24),

            // Wearable device card
            _HomeInfoCard(
              icon: Icons.watch_outlined,
              title: 'Wearable Device',
              subtitle: 'Status not available yet',
              detail: 'Waiting for device connection',
              accent: AppColors.secondaryText,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HomeInfoDetailsScreen(
                    title: 'Wearable Device',
                    icon: Icons.watch_outlined,
                    subtitle: 'Status not available yet',
                    description:
                        'The app has not received a device heartbeat yet. Once the wearable is connected to the backend, its connection status and last-seen time will appear here.',
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Latest prediction card
            _HomeInfoCard(
              icon: Icons.health_and_safety_outlined,
              title: 'Latest Prediction',
              subtitle: 'No prediction data yet',
              detail: 'AI predictions will appear here',
              accent: AppColors.cyan,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HomeInfoDetailsScreen(
                    title: 'Latest Prediction',
                    icon: Icons.health_and_safety_outlined,
                    subtitle: 'No prediction data yet',
                    description:
                        'AI prediction details will appear here after the model service is connected. Predictions will include the timestamp and any risk information supplied by the AI team.',
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Episode summary cards
            Row(
              children: const [
                Expanded(
                  child: _HomeSummaryCard(
                    icon: Icons.today_outlined,
                    title: 'Episodes Today',
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _HomeSummaryCard(
                    icon: Icons.bar_chart_outlined,
                    title: 'Episodes This Week',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Recent activity heading
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Activity',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: onOpenHistory,
                  child: const Text(
                    'See all',
                    style: TextStyle(color: AppColors.cyan),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Empty state until real data is connected
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: const [
                    Icon(
                      Icons.history,
                      color: AppColors.cyan,
                      size: 28,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Your recent events will appear here when data becomes available.',
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Live device and event data are not connected yet.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Wearable and prediction information card
class _HomeInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String detail;
  final Color accent;
  final VoidCallback onTap;

  const _HomeInfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.detail,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: accent, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: accent,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      detail,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.secondaryText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Details page opened by the Home information cards
class HomeInfoDetailsScreen extends StatelessWidget {
  final String title;
  final IconData icon;
  final String subtitle;
  final String description;

  const HomeInfoDetailsScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.subtitle,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const SizedBox(height: 18),
          Center(
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.cyan.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Icon(
                icon,
                color: AppColors.cyan,
                size: 44,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.cyan,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                description,
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  height: 1.6,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'This section will show live information after backend integration.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.secondaryText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// Daily and weekly episode summary card
class _HomeSummaryCard extends StatelessWidget {
  final IconData icon;
  final String title;

  const _HomeSummaryCard({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.cyan, size: 25),
            const SizedBox(height: 12),
            const Text(
              '—',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
