import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/context_extensions.dart';

/// Dark floating SnackBar shown when a mark-as-read request rolls back.
class NoticeRollbackSnackBar extends SnackBar {
  NoticeRollbackSnackBar({
    super.key,
    required BuildContext context,
    required String message,
    required VoidCallback onRetry,
  }) : super(
         behavior: SnackBarBehavior.floating,
         backgroundColor: context.colorScheme.inverseSurface,
         elevation: 0,
         margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
         padding: EdgeInsets.fromLTRB(16.w, 10.h, 8.w, 10.h),
         shape: RoundedRectangleBorder(
           borderRadius: BorderRadius.circular(12.r),
         ),
         content: NoticeRollbackContent(message: message, onRetry: onRetry),
       );
}

/// Message on the left and a bold amber RETRY action on the right.
class NoticeRollbackContent extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const NoticeRollbackContent({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40.h,
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: context.colorScheme.onInverseSurface,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: context.appColors.retryAction,
              textStyle: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text('retry'.tr().toUpperCase()),
          ),
        ],
      ),
    );
  }
}
