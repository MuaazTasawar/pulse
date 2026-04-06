import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'transaction_tab.dart';
import 'budget_tab.dart';
import 'subscription_tab.dart';
import 'shared_expense_tab.dart';
import 'payment_method_tab.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _animationController,
          curve: const Interval(0.0, 0.6, curve: Curves.easeInOut)),
    );
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(
          parent: _animationController,
          curve: const Interval(0.2, 1.0, curve: Curves.elasticOut)),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOutQuart)));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildTabBar() {
    return TabBar(
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      indicator: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          colors: [
            Colors.tealAccent.withOpacity(0.6),
            Colors.cyanAccent.withOpacity(0.3),
          ],
        ),
      ),
      indicatorSize: TabBarIndicatorSize.tab,
      labelColor: Colors.tealAccent,
      unselectedLabelColor: Colors.white70,
      labelStyle: GoogleFonts.orbitron(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.1,
      ),
      unselectedLabelStyle: GoogleFonts.orbitron(
        fontSize: 12,
        letterSpacing: 1.1,
      ),
      padding: const EdgeInsets.symmetric(vertical: 4),
      tabs: const [
        Tab(
          height: 52,
          icon: Icon(Icons.list_alt_rounded, size: 20),
          text: "TRANSACTIONS",
        ),
        Tab(
          height: 52,
          icon: Icon(Icons.pie_chart_outline_rounded, size: 20),
          text: "BUDGET",
        ),
        Tab(
          height: 52,
          icon: Icon(Icons.subscriptions_rounded, size: 20),
          text: "SUBSCRIPTIONS",
        ),
        Tab(
          height: 52,
          icon: Icon(Icons.group_rounded, size: 20),
          text: "SHARED",
        ),
        Tab(
          height: 52,
          icon: Icon(Icons.credit_card_rounded, size: 20),
          text: "PAYMENTS",
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return DefaultTabController(
          length: 5,
          child: Scaffold(
            extendBodyBehindAppBar: true,
            appBar: PreferredSize(
              preferredSize: const Size.fromHeight(140),
              child: ClipRRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                  child: AppBar(
                    elevation: 0,
                    backgroundColor: Colors.transparent,
                    flexibleSpace: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF1B1B2F).withOpacity(0.9),
                            const Color(0xFF0A0A2A).withOpacity(0.9),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    title: ScaleTransition(
                      scale: _scaleAnimation,
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: Row(
                          children: [
                            const FaIcon(FontAwesomeIcons.chartLine,
                                color: Colors.tealAccent, size: 22),
                            const SizedBox(width: 12),
                            Text(
                              'NEXUS TRACK',
                              style: GoogleFonts.orbitron(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.tealAccent,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    bottom: PreferredSize(
                      preferredSize: const Size.fromHeight(48),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _buildTabBar(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            body: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF0F0F1A),
                    Color(0xFF1A1A2E),
                    Color(0xFF2D2D44)
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  stops: [0.1, 0.5, 0.9],
                ),
              ),
              // ✅ FIX: removed 'const' from TabBarView so tabs can rebuild on setState
              child: TabBarView(
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  TransactionTab(),
                  BudgetTab(),
                  SubscriptionTab(),
                  SharedExpenseTab(),
                  PaymentMethodTab(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}