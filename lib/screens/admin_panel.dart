// lib/screens/admin_panel.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  String _searchQuery = '';
  int _selectedPageIndex =
      0; // 0 = Dashboard/Users view, 1 = Items Oversight view

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: Row(
        children: [
          // ── Left Sidebar (Controls screen navigation index) ──
          _Sidebar(
            currentIndex: _selectedPageIndex,
            onTabSelected: (index) {
              setState(() {
                _selectedPageIndex = index;
              });
            },
          ),

          // ── Main Layout Body ──
          Expanded(
            child: Column(
              children: [
                // Top search and profile bar
                _TopBar(onSearch: (val) => setState(() => _searchQuery = val)),

                // Dynamic body views based on active sidebar tab
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: _selectedPageIndex == 0
                        ? _buildDashboardView()
                        : _buildItemsOversightView(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // View 1: Main Dashboard (Metrics + Registered Student Directory Grid)
  Widget _buildDashboardView() {
    return Padding(
      key: const ValueKey(0),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StatsRow(),
          const SizedBox(height: 24),
          const Text(
            'Registered Users',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E1E2E),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(child: _UsersTable(searchQuery: _searchQuery)),
        ],
      ),
    );
  }

  // View 2: Items Oversight (Full Master Feed of lost/found campus ledgers)
  Widget _buildItemsOversightView() {
    return Padding(
      key: const ValueKey(1),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Item Oversight Feed',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E1E2E),
            ),
          ),
          const Text(
            'Monitor, track, or delete reported items violating campus policies.',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Expanded(child: _AdminItemsFeed(searchQuery: _searchQuery)),
        ],
      ),
    );
  }
}

// ── Sidebar Widget with Connected State Callbacks ──
class _Sidebar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  const _Sidebar({required this.currentIndex, required this.onTabSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      color: const Color(0xFF1E1E2E),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo Section
          Container(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.radar_rounded, color: Colors.white, size: 32),
                SizedBox(height: 8),
                Text(
                  'TraceIt Workspace',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Campus Admin Logs',
                  style: TextStyle(color: Colors.white54, fontSize: 13),
                ),
              ],
            ),
          ),

          const Divider(color: Colors.white12),
          const SizedBox(height: 8),

          // Sidebar Navigation items
          _sidebarItem(
            Icons.dashboard_outlined,
            'Dashboard',
            currentIndex == 0,
            () => onTabSelected(0),
          ),
          _sidebarItem(
            Icons.inventory_2_outlined,
            'Items Oversight',
            currentIndex == 1,
            () => onTabSelected(1),
          ),

          const Spacer(),
          const Divider(color: Colors.white12),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Campus Lost & Found\nv1.0.0',
              style: TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sidebarItem(
    IconData icon,
    String label,
    bool isActive,
    VoidCallback onTap,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: isActive ? Colors.white.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isActive ? Colors.white : Colors.white54,
          size: 20,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.white54,
            fontSize: 14,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        dense: true,
        onTap: onTap,
      ),
    );
  }
}

// ── Top Bar ──
class _TopBar extends StatelessWidget {
  final ValueChanged<String> onSearch;
  const _TopBar({required this.onSearch});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 320,
            child: TextField(
              onChanged: onSearch,
              decoration: InputDecoration(
                hintText: 'Search collection logs...',
                hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
                prefixIcon: const Icon(
                  Icons.search,
                  size: 18,
                  color: Colors.grey,
                ),
                filled: true,
                fillColor: const Color(0xFFF5F6FA),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.brown[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.brown.shade200),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.brown[100],
                  child: const Icon(
                    Icons.person,
                    size: 16,
                    color: Colors.brown,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'University Admin',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stats Row ──
class _StatsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
      builder: (context, userSnap) {
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('items').snapshots(),
          builder: (context, itemSnap) {
            final totalUsers = userSnap.data?.docs.length ?? 0;
            final totalItems = itemSnap.data?.docs.length ?? 0;

            final activeItems =
                itemSnap.data?.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return data['isResolved'] == false ||
                      data['isResolved'] == null;
                }).length ??
                0;

            final resolvedItems =
                itemSnap.data?.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return data['isResolved'] == true;
                }).length ??
                0;

            return Row(
              children: [
                _statCard(
                  label: 'Total Users',
                  value: totalUsers.toString(),
                  icon: Icons.people_outline,
                  color: Colors.blue,
                ),
                const SizedBox(width: 16),
                _statCard(
                  label: 'Total Items',
                  value: totalItems.toString(),
                  icon: Icons.inventory_2_outlined,
                  color: Colors.orange,
                ),
                const SizedBox(width: 16),
                _statCard(
                  label: 'Active Posts',
                  value: activeItems.toString(),
                  icon: Icons.radio_button_checked,
                  color: Colors.green,
                ),
                const SizedBox(width: 16),
                _statCard(
                  label: 'Resolved',
                  value: resolvedItems.toString(),
                  icon: Icons.check_circle_outline,
                  color: Colors.purple,
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _statCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Users Data Table Widget ──
class _UsersTable extends StatelessWidget {
  final String searchQuery;
  const _UsersTable({required this.searchQuery});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: const BoxDecoration(
              color: Color(0xFFF8F9FB),
              borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
              border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
            ),
            child: const Row(
              children: [
                Expanded(flex: 3, child: _TableHeader('User')),
                Expanded(flex: 3, child: _TableHeader('Email')),
                Expanded(flex: 2, child: _TableHeader('Registered')),
                Expanded(flex: 1, child: _TableHeader('Items')),
                Expanded(flex: 2, child: _TableHeader('Status')),
                Expanded(flex: 2, child: _TableHeader('Actions')),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.brown),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Firestore Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildEmptyState();
                }

                final docs = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>? ?? {};

                  final name = (data['name'] ?? 'Unknown')
                      .toString()
                      .toLowerCase();
                  final email = (data['email'] ?? 'No Email')
                      .toString()
                      .toLowerCase();
                  final q = searchQuery.toLowerCase();

                  return q.isEmpty || name.contains(q) || email.contains(q);
                }).toList();

                if (docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'No matching users found.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return ListView.separated(
                  itemCount: docs.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    return _UserRow(
                      uid: doc.id,
                      data: doc.data() as Map<String, dynamic>? ?? {},
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 48, color: Colors.grey),
          SizedBox(height: 12),
          Text(
            'No users found in the collection.',
            style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 4),
          Text(
            'Ensure new registrations call the database properly.',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  final String text;
  const _TableHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: Colors.grey,
        letterSpacing: 0.5,
      ),
    );
  }
}

// ── Individual User Row Implementation ──
class _UserRow extends StatelessWidget {
  final String uid;
  final Map<String, dynamic> data;

  const _UserRow({required this.uid, required this.data});

  @override
  Widget build(BuildContext context) {
    final String name = (data['name'] ?? 'Unknown').toString();
    final String email = (data['email'] ?? 'No Email Provided').toString();
    final bool isActive = data['isActive'] ?? true;
    final Timestamp? registeredAt = data['registeredAt'] as Timestamp?;

    final String avatarChar = name.isNotEmpty
        ? name.substring(0, 1).toUpperCase()
        : '?';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.brown[100],
                  child: Text(
                    avatarChar,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.brown,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              email,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              registeredAt != null
                  ? DateFormat('MMM d, yyyy').format(registeredAt.toDate())
                  : 'Recent User',
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ),
          Expanded(
            flex: 1,
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('items')
                  .where('postedByUserId', isEqualTo: uid)
                  .snapshots(),
              builder: (context, snap) {
                return Text(
                  (snap.data?.docs.length ?? 0).toString(),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isActive ? Colors.green[50] : Colors.red[50],
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                isActive ? 'Active' : 'Suspended',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isActive ? Colors.green[700] : Colors.red[700],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                IconButton(
                  onPressed: () => _showUserItems(context, uid, name),
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  color: Colors.blue,
                  tooltip: 'View Posts',
                ),
                IconButton(
                  onPressed: () async => await _toggleStatus(uid, isActive),
                  icon: Icon(
                    isActive
                        ? Icons.block_outlined
                        : Icons.check_circle_outline,
                    size: 18,
                  ),
                  color: isActive ? Colors.orange : Colors.green,
                  tooltip: 'Toggle Status',
                ),
                IconButton(
                  onPressed: () => _confirmDelete(context, uid, name),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  color: Colors.red,
                  tooltip: 'Purge Profile',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showUserItems(BuildContext context, String uid, String name) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SizedBox(
          width: 600,
          height: 500,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
                ),
                child: Row(
                  children: [
                    Text(
                      "$name's Submissions",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('items')
                      .where('postedByUserId', isEqualTo: uid)
                      .snapshots(),
                  builder: (context, snap) {
                    if (!snap.hasData || snap.data!.docs.isEmpty) {
                      return const Center(
                        child: Text(
                          'No active posts recorded.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: snap.data!.docs.length,
                      itemBuilder: (context, index) {
                        final item =
                            snap.data!.docs[index].data()
                                as Map<String, dynamic>;
                        return ListTile(
                          title: Text(item['title'] ?? 'Untitled'),
                          subtitle: Text(item['location'] ?? 'FU Campus'),
                          trailing: Text(
                            (item['status'] ?? '').toString().toUpperCase(),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.brown,
                            ),
                          ),
                        );
                      },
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

  Future<void> _toggleStatus(String uid, bool currentStatus) async {
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'isActive': !currentStatus,
    });
  }

  // FIX: Extracted batch processing tasks out of inner scoped execution blocks cleanly
  Future<void> _executePurgeBatch(String targetUid) async {
    final db = FirebaseFirestore.instance;
    final batch = db.batch();

    final items = await db
        .collection('items')
        .where('postedByUserId', isEqualTo: targetUid)
        .get();

    for (final doc in items.docs) {
      batch.delete(doc.reference);
    }

    batch.delete(db.collection('users').doc(targetUid));
    await batch.commit(); // Resolves your batch commit closure error completely
  }

  void _confirmDelete(BuildContext context, String uid, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Completely Erase User?'),
        content: Text(
          'Erase $name and purge all associated lost/found claims globally? Action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              await _executePurgeBatch(uid); // Dispatches tasks securely
            },
            child: const Text(
              'Purge All',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Master Items Oversight Feed View ──
class _AdminItemsFeed extends StatelessWidget {
  final String searchQuery;
  const _AdminItemsFeed({required this.searchQuery});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('items').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(
              child: CircularProgressIndicator(color: Colors.brown),
            );

          final filteredItems = snapshot.data!.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final title = (data['title'] ?? '').toString().toLowerCase();
            return searchQuery.isEmpty ||
                title.contains(searchQuery.toLowerCase());
          }).toList();

          if (filteredItems.isEmpty) {
            return const Center(
              child: Text(
                'No reported items match the search context.',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(20),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.4,
            ),
            itemCount: filteredItems.length,
            itemBuilder: (context, index) {
              final doc = filteredItems[index];
              final item = doc.data() as Map<String, dynamic>;
              return Card(
                elevation: 0,
                color: const Color(0xFFF8F9FB),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: item['status'] == 'lost'
                                  ? Colors.red[50]
                                  : Colors.blue[50],
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              (item['status'] ?? 'FOUND').toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: item['status'] == 'lost'
                                    ? Colors.red
                                    : Colors.blue,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_sweep_outlined,
                              color: Colors.red,
                              size: 20,
                            ),
                            onPressed: () async {
                              await FirebaseFirestore.instance
                                  .collection('items')
                                  .doc(doc.id)
                                  .delete();
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item['title'] ?? 'Missing Title',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['description'] ??
                            'No descriptive details available.',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item['location'] ?? 'FU Campus',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
