import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/seed_data.dart';
import '../state/app_state.dart';
import '../theme/anistrime_theme.dart';
import 'admin/admin_dashboard_screen.dart';
import 'anime_detail_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _handleGoogleSignIn(BuildContext context) async {
    final state = context.read<AppState>();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Launching Google Sign-In...'),
        duration: Duration(seconds: 1),
      ),
    );
    final err = await state.signInWithGoogleNative();
    if (!context.mounted) return;
    if (err == null) {
      final user = state.currentUser;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            user?.isOwner == true
                ? 'Welcome Owner! Owner Dashboard unlocked.'
                : 'Signed in as ${user?.email}',
          ),
        ),
      );
      return;
    }
    if (err == 'cancelled') return;

    // Native Google OAuth is not yet linked with google-services.json/SHA-1 on this APK.
    // Offer transparent Preview Sign-In so the user can test Google Sign-In & Owner Dashboard immediately.
    _showPreviewGoogleSignInSheet(context, oauthNote: err);
  }

  void _showPreviewGoogleSignInSheet(
    BuildContext context, {
    String? oauthNote,
  }) {
    final emailCtrl = TextEditingController();
    final nameCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AniColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AniColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AniColors.red.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.g_mobiledata_rounded,
                      color: AniColors.red,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sign in with Google',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Preview Mode (Connect Firebase OAuth for live login)',
                          style: TextStyle(
                            color: AniColors.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (oauthNote != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AniColors.card,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AniColors.border),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: AniColors.gold,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Live Google OAuth requires adding google-services.json and this APK\'s SHA-1 fingerprint in Firebase Console. Enter your Google email below to test Owner/Admin detection now.',
                          style: TextStyle(
                            color: AniColors.textSecondary,
                            fontSize: 11.5,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Google Email ID',
                  hintText: 'e.g. kf5961000@gmail.com',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Display Name (optional)',
                  hintText: 'Your name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 10),
              // Quick chip hint for testing owner email detection
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    avatar: const Icon(
                      Icons.verified_user_rounded,
                      size: 16,
                      color: AniColors.gold,
                    ),
                    label: const Text(
                      'Fill Owner Email',
                      style: TextStyle(fontSize: 11.5),
                    ),
                    backgroundColor: AniColors.card,
                    onPressed: () {
                      emailCtrl.text = AniSeedData.ownerEmail;
                      nameCtrl.text = 'AniStrime Owner';
                    },
                  ),
                  ActionChip(
                    avatar: const Icon(
                      Icons.person_rounded,
                      size: 16,
                      color: AniColors.cyan,
                    ),
                    label: const Text(
                      'Fill Viewer Demo',
                      style: TextStyle(fontSize: 11.5),
                    ),
                    backgroundColor: AniColors.card,
                    onPressed: () {
                      emailCtrl.text = 'viewer@anistrime.app';
                      nameCtrl.text = 'Anime Fan';
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.login_rounded),
                  label: const Text(
                    'Continue with Email',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                  onPressed: () async {
                    final email = emailCtrl.text.trim();
                    if (email.isEmpty || !email.contains('@')) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter a valid email address.'),
                        ),
                      );
                      return;
                    }
                    await context.read<AppState>().signInWithPreviewEmail(
                      email: email,
                      displayName: nameCtrl.text,
                    );
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    if (!context.mounted) return;
                    final isOwner = context.read<AppState>().isOwner;
                    final isAdmin =
                        context.read<AppState>().canAccessAdminPanel;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isOwner
                              ? 'Owner detected! Owner Dashboard unlocked.'
                              : isAdmin
                              ? 'Admin detected! Admin Panel unlocked.'
                              : 'Signed in as $email',
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser;

    return Scaffold(
      backgroundColor: AniColors.bg,
      appBar: AppBar(
        title: const Text('My AniStrime'),
        backgroundColor: AniColors.bg,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Account / Google Sign-In Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: user?.isOwner == true
                    ? [
                        AniColors.gold.withValues(alpha: 0.16),
                        AniColors.card,
                      ]
                    : [
                        AniColors.red.withValues(alpha: 0.14),
                        AniColors.card,
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: user?.isOwner == true
                    ? AniColors.gold.withValues(alpha: 0.55)
                    : AniColors.border,
              ),
            ),
            child: user == null
                ? Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.asset(
                          'assets/images/app_icon.png',
                          width: 68,
                          height: 68,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Sign in to AniStrime',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Sync your watchlist, resume episodes, and unlock Owner/Admin controls if authorized.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AniColors.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _handleGoogleSignIn(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(
                            Icons.g_mobiledata_rounded,
                            size: 28,
                            color: AniColors.red,
                          ),
                          label: const Text(
                            'Sign in with Google',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: user.isOwner
                                  ? AniColors.gold
                                  : user.isAdminOrOwner
                                  ? AniColors.red
                                  : AniColors.cardHover,
                            ),
                            child: user.photoUrl != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Image.network(
                                      user.photoUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Center(
                                        child: Text(
                                          user.displayName[0].toUpperCase(),
                                          style: const TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : Center(
                                    child: Text(
                                      user.displayName.isNotEmpty
                                          ? user.displayName[0].toUpperCase()
                                          : 'A',
                                      style: TextStyle(
                                        color: user.isOwner
                                            ? Colors.black
                                            : Colors.white,
                                        fontSize: 26,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.displayName,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  user.email,
                                  style: const TextStyle(
                                    color: AniColors.textSecondary,
                                    fontSize: 12.5,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  children: [
                                    _badge(
                                      user.roleLabel,
                                      user.isOwner
                                          ? AniColors.gold
                                          : user.isAdminOrOwner
                                          ? AniColors.red
                                          : AniColors.cyan,
                                      darkText: user.isOwner,
                                    ),
                                    _badge(
                                      user.isLiveGoogleAuth
                                          ? 'GOOGLE OAUTH'
                                          : 'PREVIEW AUTH',
                                      AniColors.emerald,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _handleGoogleSignIn(context),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: AniColors.border),
                              ),
                              icon: const Icon(
                                Icons.switch_account_rounded,
                                size: 18,
                              ),
                              label: const Text('Switch'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                await state.signOut();
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Signed out.')),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AniColors.red,
                                side: BorderSide(
                                  color: AniColors.red.withValues(alpha: 0.5),
                                ),
                              ),
                              icon: const Icon(Icons.logout_rounded, size: 18),
                              label: const Text('Sign Out'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),

          // Owner / Admin Dashboard Launch Card (ONLY shown when Owner or Admin!)
          if (state.canAccessAdminPanel) ...[
            const SizedBox(height: 16),
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const AdminDashboardScreen(),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: state.isOwner
                        ? const [Color(0xFF3A2B00), Color(0xFF1F1600)]
                        : const [Color(0xFF3B090D), Color(0xFF1C090B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: state.isOwner ? AniColors.gold : AniColors.red,
                    width: 1.4,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: (state.isOwner ? AniColors.gold : AniColors.red)
                            .withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        state.isOwner
                            ? Icons.workspace_premium_rounded
                            : Icons.admin_panel_settings_rounded,
                        color: state.isOwner ? AniColors.gold : AniColors.red,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.isOwner
                                ? 'Owner Dashboard'
                                : 'Admin Panel',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Manage anime, movies, cards, MP4 & Server 2 links, analytics & admins',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: Colors.white70,
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 20),
          // Quick Stats
          Row(
            children: [
              _statBox(
                'My List',
                '${state.myListIds.length}',
                Icons.bookmark_rounded,
              ),
              const SizedBox(width: 10),
              _statBox(
                'Reminders',
                '${state.reminderIds.length}',
                Icons.notifications_rounded,
              ),
              const SizedBox(width: 10),
              _statBox(
                'Watched',
                '${state.continueWatchingList.length}',
                Icons.play_circle_rounded,
              ),
            ],
          ),

          // Recent Watch History
          if (state.continueWatchingList.isNotEmpty) ...[
            const SizedBox(height: 22),
            const Text(
              'Recently Watched',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            ...state.continueWatchingList.take(4).map((p) {
              final item = state.publishedCatalog
                  .where((a) => a.id == p.animeId)
                  .firstOrNull;
              if (item == null) return const SizedBox.shrink();
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 2,
                ),
                tileColor: AniColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                leading: const Icon(
                  Icons.history_rounded,
                  color: AniColors.red,
                ),
                title: Text(
                  item.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text('${(p.fraction * 100).round()}% completed'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AnimeDetailScreen(animeId: item.id),
                  ),
                ),
              );
            }),
          ],

          const SizedBox(height: 22),
          const Text(
            'Playback Settings',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AniColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AniColors.border),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Autoplay Next Episode'),
                  subtitle: const Text('Automatically continue series playback'),
                  activeThumbColor: AniColors.red,
                  value: state.settings.autoplayNext,
                  onChanged: state.updateViewerAutoplay,
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Default Streaming Server'),
                  subtitle: Text(
                    state.settings.defaultServerSlot == 1
                        ? 'Server 1 (Primary MP4)'
                        : state.settings.secondaryServerLabel,
                  ),
                  trailing: DropdownButton<int>(
                    value: state.settings.defaultServerSlot,
                    underline: const SizedBox.shrink(),
                    dropdownColor: AniColors.card,
                    items: [
                      const DropdownMenuItem(
                        value: 1,
                        child: Text('MP4'),
                      ),
                      DropdownMenuItem(
                        value: 2,
                        child: Text(
                          state.settings.secondaryServerLabel.split(' ').first,
                        ),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) state.updateDefaultServer(v);
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AniColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AniColors.border),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: AniColors.textSecondary,
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'AniStrime v1.0.0 • Dual-Source Anime Streaming (MP4 + Custom Mirror)',
                    style: TextStyle(
                      color: AniColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String label, Color color, {bool darkText = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: darkText ? Colors.black : Colors.white,
          fontSize: 9.5,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _statBox(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AniColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AniColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: AniColors.red, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            Text(
              label,
              style: const TextStyle(
                color: AniColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
