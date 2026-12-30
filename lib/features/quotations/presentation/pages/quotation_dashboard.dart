import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ledgerly/core/theme/app_colors.dart';
import 'package:ledgerly/core/widgets/build_search_box.dart';
import 'package:ledgerly/features/auth/presentation/provider/current_employee_provider.dart';
import 'package:ledgerly/features/client/domain/entities/client_entity.dart';
import 'package:ledgerly/features/client/presentation/providers/client_providers.dart';
import 'package:ledgerly/features/quotations/domain/entities/quotation_entity.dart';
import 'package:ledgerly/features/quotations/presentation/pages/add_quotation_dialog.dart';
import 'package:ledgerly/features/quotations/presentation/pages/client_quotations_page.dart';
import 'package:ledgerly/features/quotations/presentation/providers/quotation_providers.dart';

class QuotationDashboard extends ConsumerStatefulWidget {
  const QuotationDashboard({super.key});

  @override
  ConsumerState<QuotationDashboard> createState() => _QuotationDashboardState();
}

class _QuotationDashboardState extends ConsumerState<QuotationDashboard> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quotationsAsync = ref.watch(getAllQuotationsProvider);
    final clientsAsync = ref.watch(getAllClientsProvider);
    final searchQuery = ref.watch(quotationSearchQueryProvider);
    final canCreate = ref.watch(hasPermissionProvider('quotations.create'));

    return Scaffold(
      backgroundColor: AppColors.textWhite,
      body: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quotations',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textBlack,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Select a client to open their quotation space',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                if (canCreate)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.textWhite,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 18,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => const AddQuotationDialog(),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('New Quotation'),
                  ),
              ],
            ),
            const SizedBox(height: 28),

            // Search Box
            BuildSearchBox(
              searchController: _searchController,
              searchQueryProvider: quotationSearchQueryProvider,
              onQueryChanged: (value) => ref
                  .read(quotationSearchQueryProvider.notifier)
                  .setSearchQuery(value),
              hintText:
                  'Search clients by name, department, contact, or address...',
            ),
            const SizedBox(height: 28),

            // Client Spaces List (ONLY clients with >= 1 quotation)
            Expanded(
              child: quotationsAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(
                  child: Text(
                    'Failed to load quotations: $err',
                    style: const TextStyle(color: AppColors.errorText),
                  ),
                ),
                data: (quotations) {
                  return clientsAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Center(
                      child: Text(
                        'Failed to load clients: $err',
                        style: const TextStyle(color: AppColors.errorText),
                      ),
                    ),
                    data: (clients) {
                      final clientMap = {
                        for (final c in clients) c.id: c,
                      };

                      // Group quotations by client_id (only clients that have >= 1 quotation)
                      final grouped = <int, List<QuotationEntity>>{};
                      for (final q in quotations) {
                        grouped.putIfAbsent(q.clientId, () => []).add(q);
                      }

                      final spaces = <_ClientQuotationSpace>[];
                      for (final entry in grouped.entries) {
                        final client = clientMap[entry.key];
                        if (client == null) continue;
                        final list = entry.value;
                        list.sort(
                          (a, b) => b.quotationDate.compareTo(a.quotationDate),
                        );
                        spaces.add(
                          _ClientQuotationSpace(
                            client: client,
                            quotations: list,
                            latestDate: list.first.quotationDate,
                          ),
                        );
                      }

                      // Sort client spaces by most recent quotation date descending
                      spaces.sort(
                        (a, b) => b.latestDate.compareTo(a.latestDate),
                      );

                      final query = searchQuery.trim().toLowerCase();
                      final filteredSpaces = query.isEmpty
                          ? spaces
                          : spaces.where((space) {
                              final c = space.client;
                              return c.clientName
                                      .toLowerCase()
                                      .contains(query) ||
                                  c.department.toLowerCase().contains(query) ||
                                  c.contactNumber
                                      .toLowerCase()
                                      .contains(query) ||
                                  c.clientAddress.toLowerCase().contains(query);
                            }).toList();

                      if (filteredSpaces.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.request_quote_outlined,
                                size: 64,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                spaces.isEmpty
                                    ? 'No quotations created yet'
                                    : 'No matching clients found',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                spaces.isEmpty
                                    ? 'Create your first quotation to open a client space here.'
                                    : 'Try a different search term.',
                                style: TextStyle(color: Colors.grey.shade500),
                              ),
                              if (spaces.isEmpty && canCreate) ...[
                                const SizedBox(height: 20),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: AppColors.textWhite,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 22,
                                      vertical: 14,
                                    ),
                                  ),
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (_) =>
                                          const AddQuotationDialog(),
                                    );
                                  },
                                  icon: const Icon(Icons.add),
                                  label: const Text('Create First Quotation'),
                                ),
                              ],
                            ],
                          ),
                        );
                      }

                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final crossAxisCount = constraints.maxWidth >= 1100
                              ? 3
                              : constraints.maxWidth >= 700
                              ? 2
                              : 1;

                          return GridView.builder(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  crossAxisSpacing: 20,
                                  mainAxisSpacing: 20,
                                  mainAxisExtent: 176,
                                ),
                            itemCount: filteredSpaces.length,
                            itemBuilder: (context, index) {
                              final space = filteredSpaces[index];
                              return _ClientSpaceCard(
                                space: space,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ClientQuotationsPage(
                                        client: space.client,
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClientQuotationSpace {
  final ClientEntity client;
  final List<QuotationEntity> quotations;
  final DateTime latestDate;

  const _ClientQuotationSpace({
    required this.client,
    required this.quotations,
    required this.latestDate,
  });
}

class _ClientSpaceCard extends StatelessWidget {
  final _ClientQuotationSpace space;
  final VoidCallback onTap;

  const _ClientSpaceCard({required this.space, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = space.client;
    final count = space.quotations.length;
    final latestStr = DateFormat('dd MMM yyyy').format(space.latestDate);

    return Material(
      color: AppColors.textWhite,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.dividerColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                    child: Text(
                      c.clientName.isNotEmpty
                          ? c.clientName[0].toUpperCase()
                          : 'C',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.clientName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textBlack,
                          ),
                        ),
                        if (c.department.isNotEmpty)
                          Text(
                            c.department,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.grey.shade600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$count ${count == 1 ? 'Quotation' : 'Quotations'}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (c.contactNumber.isNotEmpty)
                Row(
                  children: [
                    Icon(
                      Icons.phone_outlined,
                      size: 14,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        c.contactNumber,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              const Spacer(),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Latest: $latestStr',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Open Space',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 15,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
