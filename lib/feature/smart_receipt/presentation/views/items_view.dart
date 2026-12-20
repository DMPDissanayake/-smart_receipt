import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/resep_item.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_event.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_state.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/receipt_details_bottom_sheet.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/widgets/resept_item_card.dart';
import 'package:smart_receipt/shared/widgets/error_view.dart';
import 'package:smart_receipt/shared/widgets/receipt_app_bar.dart';

class ItemsView extends StatefulWidget {
  const ItemsView({super.key});

  @override
  State<ItemsView> createState() => _ItemsViewState();
}

class _ItemsViewState extends State<ItemsView> {
  late final ReceiptBloc _bloc;

  List<ResepItem>? resepItems = [];

  bool isLoading = true;
  Failure? loadFailure;

  @override
  void initState() {
    super.initState();
    _bloc = BlocProvider.of<ReceiptBloc>(context);
    _bloc.add(const LoadReceiptsEvent());
  }

  void _showDetailsBottomSheet(ResepItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReceiptDetailsBottomSheet(item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: RcepitAppBar(
        isGoBackEnabled: true,
        title: 'My Icomes and Expenses',
      ),
      backgroundColor: AppColors.initColors().nonChangeWhite,
      body: SafeArea(
        child: BlocListener<ReceiptBloc, ReceiptState>(
          listener: (_, state) {
            if (state is ReceiptLoading) {
              setState(() {
                isLoading = true;
              });
            } else if (state is ReceiptLoaded) {
              setState(() {
                resepItems = state.receipts;
                isLoading = false;
                loadFailure = null;
              });
            } else if (state is ReceiptError) {
              setState(() {
                isLoading = false;
                loadFailure = state.failure;
              });
            }
          },
          child: SingleChildScrollView(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : loadFailure != null && resepItems!.isEmpty
                ? ErrorView(
                    failure: loadFailure!,
                    onRetry: () => _bloc.add(const LoadReceiptsEvent()),
                  )
                : resepItems!.isEmpty
                ? Center(child: Text('No items found'))
                : Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.h),
                    child: Column(
                      children: [
                        SizedBox(height: 16.h),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: resepItems!.length,
                          itemBuilder: (context, index) {
                            final item = resepItems![index];
                            return ResepItemCard(
                              resepItem: item,
                              onTap: () {
                                _showDetailsBottomSheet(item);
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
