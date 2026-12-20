import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_receipt/utils/navigation_routes.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/app_categories.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/expense_summary.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_event.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_state.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/expense_summary_card.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/home_app_bar.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/home_quick_actions.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/receipt_details_bottom_sheet.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/receipt_result_bottom_sheet.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/recent_transactions_section.dart';
import 'package:smart_receipt/shared/widgets/error_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late final ReceiptBloc _bloc;

  List<ResepItem> _items = const [];
  ExpenseSummary? _summary;
  String _userName = '';
  bool _isLoading = true;

  /// Why the last load failed, shown when there is nothing else to show.
  Failure? _loadFailure;

  @override
  void initState() {
    super.initState();
    _bloc = BlocProvider.of<ReceiptBloc>(context);
    _load();
  }

  /// Starts (or, on Retry, restarts) the live receipts subscription.
  void _load() => _bloc.add(const WatchReceiptsEvent());

  void _showDetailsBottomSheet(ResepItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReceiptDetailsBottomSheet(item: item),
    );
  }

  void _showAddManuallyBottomSheet() {
    final defaultItem = ResepItem(
      title: '',
      price: 0.0,
      category: AppCategories.otherExpense,
      dateTime: DateTime.now(),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReceiptResultBottomSheet(
        item: defaultItem,
        onConfirm: (newItem) => _bloc.add(AddReceiptEvent(newItem)),
      ),
    );
  }

  /// The bloc reloads receipts and the summary after every write, so this
  /// only records state; it never dispatches follow-up loads.
  void _onState(BuildContext context, ReceiptState state) {
    switch (state) {
      case ReceiptLoading():
        if (_items.isEmpty) setState(() => _isLoading = true);
      case ReceiptLoaded(:final receipts):
        setState(() {
          _items = receipts;
          _isLoading = false;
          _loadFailure = null;
        });
      case HomeSummaryLoaded(:final summary, :final userName):
        setState(() {
          _summary = summary;
          _userName = userName;
          _isLoading = false;
          _loadFailure = null;
        });
      case ReceiptError(:final failure):
        setState(() {
          _isLoading = false;
          _loadFailure = failure;
        });
      default:
        break;
    }
  }

  Widget _buildSummary() {
    final summary = _summary;
    final failure = _loadFailure;
    if (summary != null) return ExpenseSummaryCard(expenseSummary: summary);
    if (failure != null && !_isLoading) {
      return ErrorView(failure: failure, onRetry: _load);
    }
    return const Center(child: CircularProgressIndicator());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.initColors().nonChangeWhite,
      body: SafeArea(
        child: BlocListener<ReceiptBloc, ReceiptState>(
          listener: _onState,
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 16.h),
                Builder(
                  builder: (context) {
                    final user = context.select<AuthBloc, AppUser?>(
                      (bloc) => bloc.state.user,
                    );
                    final authName = user?.displayName ?? '';
                    return HomeAppBar(
                      user: user,
                      // The auth name updates at once after an edit; the
                      // profile name is the fallback.
                      username: authName.isNotEmpty ? authName : _userName,
                      onTapProfile: () =>
                          Navigator.of(context).pushNamed(Routes.kAccountView),
                    );
                  },
                ),
                SizedBox(height: 16.h),
                _buildSummary(),
                SizedBox(height: 32.h),
                HomeQuickActions(onAddManually: _showAddManuallyBottomSheet),
                SizedBox(height: 24.h),
                RecentTransactionsSection(
                  items: _items,
                  isLoading: _isLoading,
                  onTapItem: _showDetailsBottomSheet,
                ),
                SizedBox(height: 16.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
