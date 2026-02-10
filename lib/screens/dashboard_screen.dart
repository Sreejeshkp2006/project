import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import '../providers/energy_provider.dart';
import '../widgets/summary_card.dart';
import '../services/auth_service.dart';
import 'device_list_screen.dart';
import 'analytics_screen.dart';
import '../widgets/energeye_logo.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  late AnimationController _bgAnimationController;
  bool _showGreeting = false;

  @override
  void initState() {
    super.initState();
    _bgAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat(reverse: true);

    // Show greeting for 5 seconds
    setState(() => _showGreeting = true);
    Timer(const Duration(seconds: 5), () {
      if (mounted) setState(() => _showGreeting = false);
    });
  }

  @override
  void dispose() {
    _bgAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final energyProvider = context.watch<EnergyProvider>();
    final isHigh = energyProvider.isHighUsage;
    final userName = energyProvider.userName ?? 'User';

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Dashboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => AuthService().logout(),
          )
        ],
      ),
      body: Stack(
        children: [
          // Subtler Animated Background
          AnimatedBuilder(
            animation: _bgAnimationController,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(Colors.green.shade800, Colors.teal.shade900, _bgAnimationController.value)!,
                      Color.lerp(Colors.green.shade600, Colors.green.shade800, _bgAnimationController.value)!,
                    ],
                  ),
                ),
              );
            },
          ),
          
          // 2. Moving Decorative Shapes
          _buildAnimatedBlobs(),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Welcome Greeting Popup (Premium Animation) ---
                  AnimatedSize(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                    child: _showGreeting 
                      ? TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 800),
                          curve: Curves.elasticOut,
                          builder: (context, value, child) {
                            final double opacity = value.clamp(0.0, 1.0);
                            return Opacity(
                              opacity: opacity,
                              child: Transform.translate(
                                offset: Offset(0, -30 * (1 - value)),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                                  margin: const EdgeInsets.only(bottom: 24),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.white.withValues(alpha: 0.2), 
                                        Colors.white.withValues(alpha: 0.1),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.2 * value), 
                                        blurRadius: 15,
                                        offset: const Offset(0, 10),
                                      )
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.white24,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.white30),
                                        ),
                                        child: const EnergEyeLogo(size: 32, color: Colors.white),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'WELCOME TO ENERGEYE',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 18,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: 1.5,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Hello, $userName! Ready to save energy today?',
                                              style: const TextStyle(
                                                color: Colors.white70, 
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        )
                      : const SizedBox(width: double.infinity),
                  ),

                  _buildAnimatedHeader('Live Consumption'),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SummaryCard(
                        title: 'Daily Cost',
                        value: '₹${energyProvider.totalDailyCost.toStringAsFixed(2)}',
                        icon: Icons.currency_rupee,
                        color: Colors.greenAccent,
                      ),
                      SummaryCard(
                        title: 'Monthly Est.',
                        value: '₹${energyProvider.totalMonthlyEstimatedCost.toStringAsFixed(2)}',
                        icon: Icons.calendar_today,
                        color: Colors.blueAccent,
                      ),
                      SummaryCard(
                        title: 'Daily Usage',
                        value: '${energyProvider.totalDailyEnergyKWh.toStringAsFixed(2)} kWh',
                        icon: Icons.electric_bolt,
                        color: Colors.orangeAccent,
                      ),
                      SummaryCard(
                        title: 'Avg Wattage',
                        value: '${energyProvider.averageWattage.toStringAsFixed(1)} W',
                        icon: Icons.auto_graph,
                        color: Colors.lightGreenAccent,
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),
                  _buildAnimatedHeader('Quick Actions', subtitle: true),
                  const SizedBox(height: 12),
                  _buildNavigationGrid(context),
                  const SizedBox(height: 32),
                  _buildTipsSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedHeader(String text, {bool subtitle = false}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(seconds: 1),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Padding(
            padding: EdgeInsets.only(left: 20 * (1 - value)),
            child: Text(
              text,
              style: TextStyle(
                fontSize: subtitle ? 14 : 18,
                fontWeight: FontWeight.w800,
                color: subtitle ? Colors.white70 : Colors.white,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedBlobs() {
    return AnimatedBuilder(
      animation: _bgAnimationController,
      builder: (context, child) {
        return Stack(
          children: [
            Align(
              alignment: Alignment(
                0.8 + 0.1 * (0.5 - _bgAnimationController.value),
                -0.4 + 0.1 * (0.5 - _bgAnimationController.value),
              ),
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.05)),
              ),
            ),
            Align(
              alignment: Alignment(
                -0.7 - 0.2 * _bgAnimationController.value,
                0.2 + 0.3 * _bgAnimationController.value,
              ),
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.greenAccent.withOpacity(0.03)),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildNavigationGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildNavCard(
          context,
          'My Devices',
          Icons.devices,
          Colors.tealAccent,
          const DeviceListScreen(),
        ),
        _buildNavCard(
          context,
          'Analytics',
          Icons.bar_chart,
          Colors.indigoAccent,
          const AnalyticsScreen(),
        ),
      ],
    );
  }

  Widget _buildNavCard(BuildContext context, String title, IconData icon, Color color, Widget screen) {
    return _NavHoverCard(
      title: title,
      icon: icon,
      color: color,
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
    );
  }

  Widget _buildTipsSection() {
    return const EnergyTipsWidget();
  }
}

class _NavHoverCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _NavHoverCard({required this.title, required this.icon, required this.color, required this.onTap});

  @override
  State<_NavHoverCard> createState() => _NavHoverCardState();
}

class _NavHoverCardState extends State<_NavHoverCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isHovered ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(_isHovered ? 0.3 : 0.1)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon, color: widget.color, size: 32),
                const SizedBox(height: 8),
                Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EnergyTipsWidget extends StatefulWidget {
  const EnergyTipsWidget({super.key});

  @override
  State<EnergyTipsWidget> createState() => _EnergyTipsWidgetState();
}

class _EnergyTipsWidgetState extends State<EnergyTipsWidget> {
  final List<String> _tips = [
    'Switching to LED bulbs can reduce lighting energy consumption by up to 80%.',
    'Unplug appliances like chargers and toasters when not in use to avoid phantom power drain.',
    'Optimize your AC: Every degree higher can save about 3-5% on cooling costs.',
    'Use natural light during the day to reduce dependence on artificial lighting.',
    'Regularly clean your refrigerator coils to improve efficiency by up to 25%.',
    'A leaking faucet can waste up to 3,000 gallons of water a year—and the energy needed to heat it!',
  ];

  int _currentTipIndex = 0;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _startRotation();
  }

  void _startRotation() {
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (mounted) {
        setState(() {
          _currentTipIndex = (_currentTipIndex + 1) % _tips.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.shade700,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.green.shade900.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.tips_and_updates, color: Colors.white, size: 24),
              SizedBox(width: 8),
              Text('Smart Energy Tip', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 60, // Fixed height to prevent layout jumps
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: Text(
                _tips[_currentTipIndex],
                key: ValueKey<int>(_currentTipIndex),
                style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
