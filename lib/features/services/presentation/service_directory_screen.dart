import 'package:flutter/material.dart';

import '../../../core/models/user_role.dart';

class ServiceDirectoryScreen extends StatefulWidget {
  const ServiceDirectoryScreen({
    super.key,
    required this.role,
  });

  final UserRole role;

  @override
  State<ServiceDirectoryScreen> createState() => _ServiceDirectoryScreenState();
}

class _ServiceDirectoryScreenState extends State<ServiceDirectoryScreen> {
  static const teal = Color(0xFF176B67);
  static const ink = Color(0xFF173A38);

  final TextEditingController searchController = TextEditingController();

  String selectedCategory = 'All';

  static const categories = [
    'All',
    'Health',
    'Psychosocial',
    'Legal',
    'Shelter',
    'Protection',
  ];

  static const services = [
    {
      'name': 'General Health Support',
      'category': 'Health',
      'description':
          'Demonstration listing for general medical care and health referrals.',
      'icon': Icons.local_hospital_outlined,
      'availability': 'Demo availability: Contact details not configured',
    },
    {
      'name': 'Psychosocial Support',
      'category': 'Psychosocial',
      'description':
          'Demonstration listing for counseling and emotional support.',
      'icon': Icons.favorite_outline,
      'availability': 'Demo availability: Contact details not configured',
    },
    {
      'name': 'Legal Assistance',
      'category': 'Legal',
      'description':
          'Demonstration listing for legal information and assistance.',
      'icon': Icons.gavel_outlined,
      'availability': 'Demo availability: Contact details not configured',
    },
    {
      'name': 'Safe Shelter Support',
      'category': 'Shelter',
      'description':
          'Demonstration listing for safe accommodation and shelter referrals.',
      'icon': Icons.home_work_outlined,
      'availability': 'Demo availability: Contact details not configured',
    },
    {
      'name': 'Protection Services',
      'category': 'Protection',
      'description':
          'Demonstration listing for protection information and support.',
      'icon': Icons.shield_outlined,
      'availability': 'Demo availability: Contact details not configured',
    },
    {
      'name': 'Community Support',
      'category': 'Psychosocial',
      'description':
          'Demonstration listing for community-based support services.',
      'icon': Icons.people_outline,
      'availability': 'Demo availability: Contact details not configured',
    },
  ];

  List<Map<String, dynamic>> get filteredServices {
    final query = searchController.text.trim().toLowerCase();

    return services.where((service) {
      final matchesCategory =
          selectedCategory == 'All' || service['category'] == selectedCategory;

      final matchesSearch = query.isEmpty ||
          service['name'].toString().toLowerCase().contains(query) ||
          service['description'].toString().toLowerCase().contains(query) ||
          service['category'].toString().toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSurvivor = widget.role == UserRole.survivor;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          isSurvivor ? 'Support services' : 'Service directory',
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: ink,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Explore different types of support available in this demonstration.',
          style: TextStyle(
            color: Colors.blueGrey,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF4DF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, color: Colors.brown),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Demo information only. No real providers or contact details are configured.',
                  style: TextStyle(
                    color: Colors.brown,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search support services...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: searchController.text.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      searchController.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close),
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Categories',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 17,
            color: ink,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: categories.map((category) {
            return ChoiceChip(
              label: Text(category),
              selected: selectedCategory == category,
              selectedColor: const Color(0xFFD8ECE8),
              onSelected: (_) {
                setState(() => selectedCategory = category);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 22),
        Text(
          '${filteredServices.length} services found',
          style: const TextStyle(
            color: Colors.blueGrey,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        if (filteredServices.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 35),
            child: Column(
              children: [
                Icon(Icons.search_off, size: 45, color: Colors.blueGrey),
                SizedBox(height: 12),
                Text(
                  'No services found',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Try another search or category.',
                  style: TextStyle(color: Colors.blueGrey),
                ),
              ],
            ),
          )
        else
          ...filteredServices.map(
            (service) => serviceCard(service),
          ),
      ],
    );
  }

  Widget serviceCard(Map<String, dynamic> service) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE3EAE7)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: const Color(0xFFE5F1EF),
          child: Icon(
            service['icon'] as IconData,
            color: teal,
          ),
        ),
        title: Text(
          service['name'] as String,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: ink,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            service['category'] as String,
            style: const TextStyle(color: Colors.blueGrey),
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => showServiceDetails(service),
      ),
    );
  }

  void showServiceDetails(Map<String, dynamic> service) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        bool consentGiven = false;

        return StatefulBuilder(
          builder: (context, updateSheet) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  22,
                  12,
                  22,
                  22 + MediaQuery.of(context).viewInsets.bottom,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: const Color(0xFFE5F1EF),
                        child: Icon(
                          service['icon'] as IconData,
                          color: teal,
                          size: 29,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        service['name'] as String,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Chip(
                        label: Text(service['category'] as String),
                        backgroundColor: const Color(0xFFE5F1EF),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        service['description'] as String,
                        style: const TextStyle(height: 1.6),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Availability',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        service['availability'] as String,
                        style: const TextStyle(
                          color: Colors.blueGrey,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Divider(),
                      const SizedBox(height: 8),
                      const Text(
                        'Demonstration referral request',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'No referral will be sent or stored. This prototype only demonstrates a consent step.',
                        style: TextStyle(
                          color: Colors.blueGrey,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: consentGiven,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: const Text(
                          'I understand this is a demonstration and agree to continue.',
                          style: TextStyle(fontSize: 13),
                        ),
                        onChanged: (value) {
                          updateSheet(
                            () => consentGiven = value ?? false,
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: consentGiven
                              ? () {
                                  Navigator.pop(sheetContext);
                                  ScaffoldMessenger.of(this.context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Demo only: no referral was created or transmitted.',
                                        ),
                                      ),
                                    );
                                }
                              : null,
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text('Continue'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
