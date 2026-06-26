import 'package:flutter/material.dart';
import 'package:lost_found_app/providers/auth_provider.dart';
import 'package:provider/provider.dart';

import '../models/item_model.dart';
import '../providers/item_provider.dart';
import 'item_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final itemProvider = context.watch<ItemProvider>();
    final String displayName = auth.user?.displayName ?? "User";

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, // align text left
            children: [
              Text(
                'Hello, $displayName',
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 28,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                "Check what was found around campus today.",
                style: TextStyle(color: Color(0xff464555), fontSize: 16),
              ),
              const SizedBox(height: 22),

              // Search bar.
              TextFormField(
                onChanged: (value) {
                  context.read<ItemProvider>().updateSearchQuery(value);
                },
                decoration: InputDecoration(
                  hintText: "Search for lost items..",
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: Colors.brown,
                      width: 1.5,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              //Category tab.
              _buildFilterTabs(context),

              const SizedBox(height: 12),

              Expanded(
                child: StreamBuilder<List<ItemModel>>(
                  stream: itemProvider.itemsStream, // stable stream reference
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    }
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text('No items posted yet.'));
                    }

                    // Apply filters here — runs every time provider notifies
                    final items = itemProvider.applyFilters(snapshot.data!);

                    if (items.isEmpty) {
                      return const Center(
                        child: Text('No items match your filter.'),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.only(top: 4),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        return ItemCard(item: items[index]);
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
}

//widget itemcard.
class ItemCard extends StatelessWidget {
  final ItemModel item;

  const ItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ItemDetailScreen(item: item)),
        );
      },
      child: Card(
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 16),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior:
            Clip.antiAlias, // makes image respect card's border radius
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image section with badge overlaid ──
            Stack(
              children: [
                // Full-width image
                SizedBox(
                  width: double.infinity,
                  height: 200,
                  child: item.imageUrl.isNotEmpty
                      ? Image.network(
                          item.imageUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              color: Colors.grey[200],
                              child: const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return _placeholderImage();
                          },
                        )
                      : _placeholderImage(),
                ),

                // Status badge — top left corner
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _badgeColor(),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _badgeText(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),

                // Bookmark icon — top right corner
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.bookmark_border_rounded,
                      size: 20,
                      color: Colors.black54,
                    ),
                  ),
                ),
              ],
            ),

            // ── Details section ──
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 6),

                  // Location row
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          item.location,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Bottom row: date + View Details
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_statusWord()} ${_formatDate(item.timestamp)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          // Navigate to detail screen later (Day 9)
                        },
                        child: Text(
                          'View Details',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ──

  Widget _placeholderImage() {
    return Container(
      width: double.infinity,
      height: 200,
      color: Colors.grey[200],
      child: const Icon(Icons.image_outlined, size: 48, color: Colors.grey),
    );
  }

  Color _badgeColor() {
    if (item.isResolved) return Colors.grey;
    return item.status == 'found' ? const Color(0xFF2196F3) : Colors.red;
  }

  String _badgeText() {
    if (item.isResolved) return 'RESOLVED';
    return item.status.toUpperCase();
  }

  String _statusWord() {
    if (item.isResolved) return 'Resolved';
    return item.status == 'found' ? 'Found' : 'Lost';
  }
}

String _formatDate(DateTime date) {
  final now = DateTime.now();
  final diff = now.difference(date);

  if (diff.inMinutes < 60) return '${diff.inMinutes} minutes ago';
  if (diff.inHours < 24) return '${diff.inHours} hours ago';
  if (diff.inDays == 1) return 'Yesterday';
  if (diff.inDays < 7) return '${diff.inDays} days ago';
  return '${date.day}/${date.month}/${date.year}';
}

// widget category tabs.
Widget _buildFilterTabs(BuildContext context) {
  // Use watch to listen for the current selection so the UI updates
  final provider = context.watch<ItemProvider>();
  final categories = [
    "All Items",
    "Electronics",
    "Keys",
    "Wallets",
    "Documents",
  ];

  return SizedBox(
    height: 50, // Increased height slightly to prevent clipping of the chips
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: categories.length,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
      ), // Padding for better start/end alignment
      itemBuilder: (context, index) {
        final category = categories[index];
        final isSelected = provider.selectedCategory == category;

        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(category),
            selected: isSelected,
            // FIX: Match the method name 'updateCategory' from your Provider
            onSelected: (bool selected) {
              if (selected) {
                context.read<ItemProvider>().updateCategory(category);
              }
            },
            selectedColor: Colors.brown,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 13,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            side: BorderSide(
              color: isSelected ? Colors.brown : Colors.grey.shade200,
            ),
            // Disables the default checkmark icon for a cleaner "tab" look
            showCheckmark: false,
          ),
        );
      },
    ),
  );
}
