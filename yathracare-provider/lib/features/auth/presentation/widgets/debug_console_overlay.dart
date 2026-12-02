import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/constants/app_colors.dart';
import 'package:yathracare_provider/core/constants/app_text_styles.dart';
import 'package:yathracare_provider/core/debug/debug_log_service.dart';
import 'package:yathracare_provider/features/auth/providers/auth_providers.dart';

/// Renders a dedicated Debug OTP banner in development/debug mode.
class DebugOtpBanner extends ConsumerWidget {
  const DebugOtpBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!kDebugMode) return const SizedBox.shrink();

    final authState = ref.watch(authNotifierProvider);

    return ValueListenableBuilder<String?>(
      valueListenable: DebugLogService.instance.latestOtpNotifier,
      builder: (context, latestDetectedOtp, _) {
        final effectiveOtp = authState.debugOtp ?? latestDetectedOtp;

        if (effectiveOtp == null || effectiveOtp.isEmpty) {
          return Container(
            margin: const EdgeInsets.only(top: 8, bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF86EFAC), width: 1),
            ),
            child: Row(
              children: [
                const Icon(Icons.bug_report_outlined,
                    size: 14, color: Color(0xFF16A34A)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Debug: Waiting for OTP from API/flow...',
                    style: AppTextStyles.caption(color: const Color(0xFF15803D))
                        .copyWith(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return Container(
          margin: const EdgeInsets.only(top: 8, bottom: 6),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF3B82F6), width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x18000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                runSpacing: 2,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'DEV / DEBUG OTP',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const Text(
                    'From API Response / Flow',
                    style: TextStyle(
                      color: Color(0xFF1D4ED8),
                      fontSize: 9.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: effectiveOtp.split('').map((digit) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2.5),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: const Color(0xFF2563EB), width: 1.2),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x10000000),
                            blurRadius: 2,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Text(
                        digit,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E3A8A),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      minimumSize: const Size(0, 32),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    icon: const Icon(Icons.flash_on_rounded, size: 14),
                    label: const Text(
                      'Auto-Fill OTP',
                      style:
                          TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      ref
                          .read(authNotifierProvider.notifier)
                          .fillDebugOtp(effectiveOtp);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Auto-filled OTP: $effectiveOtp'),
                          duration: const Duration(seconds: 1),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF2563EB),
                      side: const BorderSide(
                          color: Color(0xFF2563EB), width: 1.1),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      minimumSize: const Size(0, 32),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 13),
                    label: const Text(
                      'Copy',
                      style:
                          TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: effectiveOtp));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('OTP copied to clipboard!'),
                          duration: Duration(seconds: 1),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Collapsible in-app debug console section embedded cleanly inside the login card/screen.
class DebugConsoleSection extends ConsumerStatefulWidget {
  const DebugConsoleSection({super.key});

  @override
  ConsumerState<DebugConsoleSection> createState() =>
      _DebugConsoleSectionState();
}

class _DebugConsoleSectionState extends ConsumerState<DebugConsoleSection> {
  bool _isExpanded = false;
  String _filter = 'ALL'; // ALL, NETWORK, AUTH, ERRORS
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _copyAllLogs() {
    final allText = DebugLogService.instance.logs
        .map((e) => '[${e.formattedTime}] ${e.message}')
        .join('\n');
    Clipboard.setData(ClipboardData(text: allText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All logs copied to clipboard!'),
        duration: Duration(seconds: 1),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  List<DebugLogEntry> _getFilteredLogs() {
    final logs = DebugLogService.instance.logs;
    if (_filter == 'NETWORK') {
      return logs
          .where((l) =>
              l.level == DebugLogLevel.network ||
              l.message.contains('DIO') ||
              l.message.contains('HTTP'))
          .toList();
    } else if (_filter == 'AUTH') {
      return logs
          .where((l) =>
              l.message.contains('Auth') ||
              l.message.contains('OTP') ||
              l.message.contains('otp'))
          .toList();
    } else if (_filter == 'ERRORS') {
      return logs
          .where((l) =>
              l.level == DebugLogLevel.error ||
              l.level == DebugLogLevel.warning)
          .toList();
    }
    return logs;
  }

  Color _getEntryColor(DebugLogEntry entry) {
    switch (entry.level) {
      case DebugLogLevel.error:
        return const Color(0xFFF87171);
      case DebugLogLevel.warning:
        return const Color(0xFFFBBF24);
      case DebugLogLevel.success:
        return const Color(0xFF4ADE80);
      case DebugLogLevel.network:
        return const Color(0xFF38BDF8);
      case DebugLogLevel.info:
        return const Color(0xFFE2E8F0);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();

    return ValueListenableBuilder<int>(
      valueListenable: DebugLogService.instance.logCountNotifier,
      builder: (context, count, _) {
        final filteredLogs = _getFilteredLogs();
        final latestOtp = DebugLogService.instance.latestOtp;

        return Container(
          margin: const EdgeInsets.only(top: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF334155), width: 1),
            boxShadow: const [
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Toggle Bar
              InkWell(
                onTap: () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.terminal_rounded,
                          size: 15, color: Color(0xFF38BDF8)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'In-App Debug Logs ($count)',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (latestOtp != null && latestOtp.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF16A34A),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'OTP: $latestOtp',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Icon(
                        _isExpanded
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        size: 18,
                        color: const Color(0xFF94A3B8),
                      ),
                    ],
                  ),
                ),
              ),

              // Expanded Terminal Content
              if (_isExpanded) ...[
                const Divider(color: Color(0xFF334155), height: 1),

                // Controls Bar: Filter Chips & Action Icons
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children:
                                ['ALL', 'NETWORK', 'AUTH', 'ERRORS'].map((tab) {
                              final isSelected = _filter == tab;
                              return Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: ChoiceChip(
                                  label: Text(tab),
                                  selected: isSelected,
                                  selectedColor: const Color(0xFF2563EB),
                                  backgroundColor: const Color(0xFF1E293B),
                                  labelStyle: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : const Color(0xFF94A3B8),
                                    fontSize: 9.5,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                  padding: EdgeInsets.zero,
                                  visualDensity: VisualDensity.compact,
                                  onSelected: (val) {
                                    if (val) {
                                      setState(() {
                                        _filter = tab;
                                      });
                                    }
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      Tooltip(
                        message: 'Copy all logs',
                        child: InkWell(
                          onTap: _copyAllLogs,
                          borderRadius: BorderRadius.circular(4),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.copy_all_rounded,
                                size: 16, color: Color(0xFF94A3B8)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Tooltip(
                        message: 'Clear logs',
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              DebugLogService.instance.clearLogs();
                            });
                          },
                          borderRadius: BorderRadius.circular(4),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.delete_sweep_rounded,
                                size: 16, color: Color(0xFF94A3B8)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(color: Color(0xFF1E293B), height: 1),

                // Log Text Area
                Container(
                  height: 180,
                  color: const Color(0xFF090D16),
                  child: filteredLogs.isEmpty
                      ? const Center(
                          child: Text(
                            'No logs captured yet in this filter.\nTrigger an action like Send OTP to view real-time logs.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Color(0xFF64748B), fontSize: 10.5),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 6),
                          itemCount: filteredLogs.length,
                          itemBuilder: (context, index) {
                            final entry = filteredLogs[index];
                            final color = _getEntryColor(entry);

                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: InkWell(
                                onTap: () {
                                  Clipboard.setData(
                                      ClipboardData(text: entry.message));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Log copied to clipboard'),
                                      duration: Duration(milliseconds: 800),
                                    ),
                                  );
                                },
                                borderRadius: BorderRadius.circular(3),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '[${entry.formattedTime}] ',
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        color: Color(0xFF64748B),
                                        fontSize: 9.5,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        entry.message,
                                        style: TextStyle(
                                          fontFamily: 'monospace',
                                          color: color,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
