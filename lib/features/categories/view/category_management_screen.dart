import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:thogai/core/themes/app_theme.dart';
import 'package:thogai/core/utils/Ad_Helper.dart';

import 'package:uuid/uuid.dart';
import '../../../models/category_model.dart';
import '../../../repository/category_repository.dart';

class CategoryManagementScreen extends StatefulWidget {
  const CategoryManagementScreen({super.key});

  @override
  State<CategoryManagementScreen> createState() => _CategoryManagementScreenState();
}

class _CategoryManagementScreenState extends State<CategoryManagementScreen> with SingleTickerProviderStateMixin {
  final CategoryRepository _repository = CategoryRepository();
  final TextEditingController _controller = TextEditingController();
  late AnimationController _fabAnimationController;
  
  BannerAd? _bannerAd;
  bool _isBannerAdLoaded = false;
  bool _isAdLoading = true;
  
  String _selectedType = "expense";
  String _filterType = "all";

  final List<CategoryModel> _defaultCategories = [
    CategoryModel(id: const Uuid().v4(), name: "Food", icon: "default", type: "expense"),
    CategoryModel(id: const Uuid().v4(), name: "Transport", icon: "default", type: "expense"),
    CategoryModel(id: const Uuid().v4(), name: "Shopping", icon: "default", type: "expense"),
    CategoryModel(id: const Uuid().v4(), name: "Bills", icon: "default", type: "expense"),
    CategoryModel(id: const Uuid().v4(), name: "Entertainment", icon: "default", type: "expense"),
    CategoryModel(id: const Uuid().v4(), name: "Health", icon: "default", type: "expense"),
    CategoryModel(id: const Uuid().v4(), name: "Salary", icon: "default", type: "income"),
  ];

  @override
  void initState() {
    super.initState();
    _fabAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _loadDefaultCategories();
    _loadBannerAd();
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    _controller.dispose();
    _bannerAd?.dispose();
    super.dispose();
  }

  void _loadDefaultCategories() {
    final existingCategories = _repository.getCategories();
    if (existingCategories.isEmpty) {
      for (var category in _defaultCategories) {
        _repository.addCategory(category);
      }
    }
    setState(() {});
  }

  void _loadBannerAd() {
    setState(() {
      _isAdLoading = true;
    });

    _bannerAd = BannerAd(
      adUnitId: AdHelper.dashboardBannerAdUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) return;
          setState(() {
            _isBannerAdLoaded = true;
            _isAdLoading = false;
          });
        },
        onAdFailedToLoad: (ad, err) {
          if (!mounted) return;
          setState(() {
            _isAdLoading = false;
            _isBannerAdLoaded = false;
          });
          ad.dispose();
          debugPrint('Dashboard BannerAd failed to load: $err');
        },
      ),
    );

    _bannerAd!.load();
  }

  IconData _getCategoryIcon(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'food': return Icons.restaurant_rounded;
      case 'transport': return Icons.directions_car_rounded;
      case 'shopping': return Icons.shopping_bag_rounded;
      case 'bills': return Icons.receipt_long_rounded;
      case 'entertainment': return Icons.movie_rounded;
      case 'health': return Icons.local_hospital_rounded;
      case 'salary':
      case 'income': return Icons.account_balance_wallet_rounded;
      default: return Icons.category_rounded;
    }
  }

  Color _getCategoryColor(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'food': return const Color(0xFF00BFA5);
      case 'transport': return const Color(0xFF2196F3);
      case 'shopping': return const Color(0xFFFFB300);
      case 'bills': return const Color(0xFF9C27B0);
      case 'entertainment': return const Color(0xFFFF5252);
      case 'health': return const Color(0xFF4CAF50);
      case 'salary':
      case 'income': return const Color(0xFF00BCD4);
      default: return const Color(0xFF757575);
    }
  }

  List<CategoryModel> _getFilteredCategories() {
    final categories = _repository.getCategories();
    if (_filterType == "all") return categories;
    return categories.where((cat) => (cat.type ?? "expense") == _filterType).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredCategories = _getFilteredCategories();
    final allCategories = _repository.getCategories();
    final expenseCount = allCategories.where((c) => (c.type ?? "expense") == "expense").length;
    final incomeCount = allCategories.where((c) => c.type == "income").length;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.cardBackground(context),
        elevation: 0,
        title: Text(
          'Manage Categories',
          style: GoogleFonts.urbanist(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary(context),
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Theme.of(context).dividerColor),
        ),
        actions: [
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  _showAddDialog();
                },
                child: Text(
                  "Add New",
                  style: GoogleFonts.urbanist(
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.add,
                  color: Theme.of(context).colorScheme.primary,
                ),
                onPressed: () {
                  _showAddDialog();
                },
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Statistics Card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.primary.withOpacity(0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: AppTheme.getElevatedShadow(
                context,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    icon: Icons.grid_view_rounded,
                    label: "Total",
                    value: "${allCategories.length}",
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: Theme.of(context).colorScheme.onPrimary.withOpacity(0.3),
                ),
                Expanded(
                  child: _buildStatItem(
                    icon: Icons.arrow_circle_down_rounded,
                    label: "Expense",
                    value: "$expenseCount",
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: Theme.of(context).colorScheme.onPrimary.withOpacity(0.3),
                ),
                Expanded(
                  child: _buildStatItem(
                    icon: Icons.arrow_circle_up_rounded,
                    label: "Income",
                    value: "$incomeCount",
                  ),
                ),
              ],
            ),
          ),

          // Filter Chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildFilterChip("All", "all"),
                const SizedBox(width: 8),
                _buildFilterChip("Expense", "expense"),
                const SizedBox(width: 8),
                _buildFilterChip("Income", "income"),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Categories List
          Expanded(
            child: filteredCategories.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredCategories.length,
                    itemBuilder: (context, index) {
                      final category = filteredCategories[index];
                      return _buildCategoryCard(category, index);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: ScaleTransition(
        scale: Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: _fabAnimationController, curve: Curves.elasticOut),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.primary,
                Theme.of(context).colorScheme.primary.withOpacity(0.8),
              ],
            ),
            boxShadow: AppTheme.getElevatedShadow(
              context,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          child: FloatingActionButton.extended(
            onPressed: _showAddDialog,
            backgroundColor: Colors.transparent,
            elevation: 0,
            icon: Icon(
              Icons.add_rounded,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
            label: Text(
              'Add Category',
              style: GoogleFonts.urbanist(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildAdBottomBar(),
    );
  }

  Widget _buildAdBottomBar() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        boxShadow: AppTheme.getCardShadow(context),
      ),
      child: SafeArea(
        top: false,
        child: _isAdLoading
            ? Container(
                height: 50,
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.textMuted(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Loading Ad...',
                      style: GoogleFonts.urbanist(
                        fontSize: 12,
                        color: AppTheme.textSecondary(context),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )
            : _isBannerAdLoaded && _bannerAd != null
                ? Container(
                    alignment: Alignment.center,
                    width: _bannerAd!.size.width.toDouble(),
                    height: _bannerAd!.size.height.toDouble(),
                    child: AdWidget(ad: _bannerAd!),
                  )
                : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          color: Theme.of(context).colorScheme.onPrimary,
          size: 24,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.urbanist(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.urbanist(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onPrimary.withOpacity(0.9),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filterType == value;
    Color chipColor = Theme.of(context).colorScheme.primary;
    
    if (value == "expense") chipColor = AppTheme.errorColor(context);
    if (value == "income") chipColor = AppTheme.successColor(context);

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _filterType = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? chipColor : AppTheme.cardBackground(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? chipColor : Theme.of(context).dividerColor,
              width: 1.5,
            ),
            boxShadow: isSelected
                ? AppTheme.getCardShadow(context, color: chipColor)
                : [],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.urbanist(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isSelected
                  ? Colors.white
                  : AppTheme.textSecondary(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(CategoryModel category, int index) {
    final categoryColor = _getCategoryColor(category.name);
    final categoryIcon = _getCategoryIcon(category.name);
    final categoryType = category.type ?? "expense";

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + (index * 50)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.cardBackground(context),
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppTheme.getCardShadow(context),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _showEditDialog(category),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Icon Container
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [categoryColor, categoryColor.withOpacity(0.7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: categoryColor.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(categoryIcon, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 16),
                  
                  // Category Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.name,
                          style: GoogleFonts.urbanist(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: (categoryType == 'income'
                                    ? AppTheme.successColor(context)
                                    : AppTheme.errorColor(context))
                                .withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            categoryType.toUpperCase(),
                            style: GoogleFonts.urbanist(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: categoryType == 'income'
                                  ? AppTheme.successColor(context)
                                  : AppTheme.errorColor(context),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Action Buttons
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildActionButton(
                        icon: Icons.edit_rounded,
                        color: AppTheme.infoColor(context),
                        onPressed: () => _showEditDialog(category),
                      ),
                      const SizedBox(width: 4),
                      _buildActionButton(
                        icon: Icons.delete_rounded,
                        color: AppTheme.errorColor(context),
                        onPressed: () => _showDeleteConfirmation(category),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: 18, color: color),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppTheme.elevatedCard(context),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.category_rounded,
              size: 64,
              color: AppTheme.textMuted(context),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No Categories Found',
            style: GoogleFonts.urbanist(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try changing your filter or add a new category',
            style: GoogleFonts.urbanist(
              fontSize: 14,
              color: AppTheme.textSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddDialog() {
    _controller.clear();
    _selectedType = "expense";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext statefulContext, StateSetter setStateInner) {
            return Container(
              decoration: BoxDecoration(
                color: AppTheme.cardBackground(context),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                top: 12,
                left: 24,
                right: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag Handle
                  Container(
                    width: 48,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppTheme.textMuted(context).withOpacity(0.3),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Header with Icon
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.add_circle_rounded,
                          color: Theme.of(context).colorScheme.primary,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Add New Category',
                        style: GoogleFonts.urbanist(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  
                  // Category Name Input
                  TextField(
                    controller: _controller,
                    autofocus: true,
                    style: GoogleFonts.urbanist(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary(context),
                    ),
                    decoration: InputDecoration(
                      labelText: "Category Name",
                      labelStyle: GoogleFonts.urbanist(
                        color: AppTheme.textSecondary(context),
                        fontSize: 14,
                      ),
                      hintText: "e.g., Subscriptions, Side Hustle",
                      hintStyle: GoogleFonts.urbanist(
                        color: AppTheme.textMuted(context),
                      ),
                      prefixIcon: Icon(
                        Icons.drive_file_rename_outline_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      filled: true,
                      fillColor: AppTheme.elevatedCard(context),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Category Type Selection
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.elevatedCard(context),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildTypeOption(
                            label: "Expense",
                            icon: Icons.arrow_circle_down_rounded,
                            color: AppTheme.errorColor(context),
                            isSelected: _selectedType == "expense",
                            onTap: () => setStateInner(() => _selectedType = "expense"),
                          ),
                        ),
                        Expanded(
                          child: _buildTypeOption(
                            label: "Income",
                            icon: Icons.arrow_circle_up_rounded,
                            color: AppTheme.successColor(context),
                            isSelected: _selectedType == "income",
                            onTap: () => setStateInner(() => _selectedType = "income"),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            side: BorderSide(
                              color: Theme.of(context).dividerColor,
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            'Cancel',
                            style: GoogleFonts.urbanist(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textSecondary(context),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            if (_controller.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Please enter a category name',
                                    style: GoogleFonts.urbanist(),
                                  ),
                                  backgroundColor: AppTheme.errorColor(context),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              );
                              return;
                            }
                            
                            var category = CategoryModel(
                              id: const Uuid().v4(),
                              name: _controller.text.trim(),
                              icon: "default",
                              type: _selectedType,
                            );
                            
                            _repository.addCategory(category);
                            _controller.clear();
                            
                            if (mounted) setState(() {});
                            Navigator.pop(context);
                            
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Category added successfully!',
                                  style: GoogleFonts.urbanist(),
                                ),
                                backgroundColor: AppTheme.successColor(context),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            foregroundColor: Theme.of(context).colorScheme.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Add Category',
                            style: GoogleFonts.urbanist(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showEditDialog(CategoryModel category) {
    final editController = TextEditingController(text: category.name);
    String currentType = category.type ?? "expense";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext statefulContext, StateSetter setStateInner) {
            return Container(
              decoration: BoxDecoration(
                color: AppTheme.cardBackground(context),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                top: 12,
                left: 24,
                right: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag Handle
                  Container(
                    width: 48,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppTheme.textMuted(context).withOpacity(0.3),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Header with Icon
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.infoColor(context).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.edit_rounded,
                          color: AppTheme.infoColor(context),
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Edit Category',
                        style: GoogleFonts.urbanist(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  
                  // Category Name Input
                  TextField(
                    controller: editController,
                    autofocus: true,
                    style: GoogleFonts.urbanist(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary(context),
                    ),
                    decoration: InputDecoration(
                      labelText: "Category Name",
                      labelStyle: GoogleFonts.urbanist(
                        color: AppTheme.textSecondary(context),
                        fontSize: 14,
                      ),
                      prefixIcon: Icon(
                        Icons.drive_file_rename_outline_rounded,
                        color: AppTheme.infoColor(context),
                      ),
                      filled: true,
                      fillColor: AppTheme.elevatedCard(context),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Category Type Selection
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.elevatedCard(context),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildTypeOption(
                            label: "Expense",
                            icon: Icons.arrow_circle_down_rounded,
                            color: AppTheme.errorColor(context),
                            isSelected: currentType == "expense",
                            onTap: () => setStateInner(() => currentType = "expense"),
                          ),
                        ),
                        Expanded(
                          child: _buildTypeOption(
                            label: "Income",
                            icon: Icons.arrow_circle_up_rounded,
                            color: AppTheme.successColor(context),
                            isSelected: currentType == "income",
                            onTap: () => setStateInner(() => currentType = "income"),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                  
                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            side: BorderSide(
                              color: Theme.of(context).dividerColor,
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            'Cancel',
                            style: GoogleFonts.urbanist(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textSecondary(context),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            if (editController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Please enter a category name',
                                    style: GoogleFonts.urbanist(),
                                  ),
                                  backgroundColor: AppTheme.errorColor(context),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              );
                              return;
                            }
                            
                            _repository.addCategory(CategoryModel(
                              id: category.id,
                              name: editController.text.trim(),
                              icon: category.icon,
                              type: currentType,
                            ));
                            
                            Navigator.pop(context);
                            if (mounted) setState(() {});
                            
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Category updated successfully!',
                                  style: GoogleFonts.urbanist(),
                                ),
                                backgroundColor: AppTheme.successColor(context),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            foregroundColor: Theme.of(context).colorScheme.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Save Changes',
                            style: GoogleFonts.urbanist(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTypeOption({
    required String label,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : AppTheme.textSecondary(context),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.urbanist(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : AppTheme.textSecondary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(CategoryModel category) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.cardBackground(context),
            borderRadius: BorderRadius.circular(24),
            boxShadow: AppTheme.getElevatedShadow(context),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Warning Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.errorColor(context).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.warning_rounded,
                  color: AppTheme.errorColor(context),
                  size: 48,
                ),
              ),
              const SizedBox(height: 24),
              
              // Title
              Text(
                'Delete Category',
                style: GoogleFonts.urbanist(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary(context),
                ),
              ),
              const SizedBox(height: 12),
              
              // Message
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: GoogleFonts.urbanist(
                    fontSize: 15,
                    color: AppTheme.textSecondary(context),
                    height: 1.5,
                  ),
                  children: [
                    const TextSpan(text: 'Are you sure you want to delete '),
                    TextSpan(
                      text: '"${category.name}"',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                    const TextSpan(text: '?\n\nThis action cannot be undone.'),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        side: BorderSide(
                          color: Theme.of(context).dividerColor,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.urbanist(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textSecondary(context),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        _repository.deleteCategory(category.id);
                        Navigator.pop(context);
                        if (mounted) setState(() {});
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Category deleted successfully!',
                              style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
                            ),
                            backgroundColor: AppTheme.errorColor(context),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.errorColor(context),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Delete',
                        style: GoogleFonts.urbanist(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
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