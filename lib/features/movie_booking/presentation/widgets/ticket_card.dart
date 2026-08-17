import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:movie_ticket_booking/core/theme/app_colors.dart';
import 'package:movie_ticket_booking/features/movie_booking/data/models/ticket.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class TicketCard extends StatefulWidget {
  final Ticket ticket;

  const TicketCard({
    super.key,
    required this.ticket,
  });

  @override
  State<TicketCard> createState() => _TicketCardState();
}

class _TicketCardState extends State<TicketCard> {
  final GlobalKey _globalKey = GlobalKey();
  bool _isSharing = false;

  Future<void> _shareTicket() async {
    setState(() => _isSharing = true);
    try {
      // Small delay to ensure any layout changes (like hiding the share button) are rendered
      await Future.delayed(const Duration(milliseconds: 50));
      
      final RenderRepaintBoundary boundary =
          _globalKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      final Uint8List pngBytes = byteData!.buffer.asUint8List();

      final tempDir = await getTemporaryDirectory();
      final file = await File('${tempDir.path}/ticket_${widget.ticket.id}.png').create();
      await file.writeAsBytes(pngBytes);

      await Share.shareXFiles([XFile(file.path)],
          text: 'Here is my movie ticket for ${widget.ticket.movieTitle}!');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to share ticket')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.transparent,
      elevation: 0,
      child: RepaintBoundary(
        key: _globalKey,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.darkAsh, // Darker distinct background
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.lightAsh.withOpacity(0.2)),
            boxShadow: const [
              BoxShadow(
                color: Colors.black45,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Section (Movie Info)
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            widget.ticket.movieTitle,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (!_isSharing)
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: const Icon(Icons.share, color: AppColors.red),
                            onPressed: _shareTicket,
                            tooltip: 'Share Ticket',
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildInfoRow('Date', widget.ticket.showDate),
                    const SizedBox(height: 12),
                    _buildInfoRow('Time', widget.ticket.showTime),
                    const SizedBox(height: 12),
                    _buildInfoRow('Seats', widget.ticket.seatNumbers.join(', ')),
                  ],
                ),
              ),
              // Dashed Divider Section
              Row(
                children: [
                  _buildTicketCutout(isLeft: true),
                  Expanded(child: _buildDashedDivider()),
                  _buildTicketCutout(isLeft: false),
                ],
              ),
              // Bottom Section (Price Info)
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Price',
                          style: TextStyle(
                            color: AppColors.accent,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'GH₵${widget.ticket.totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.red.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        '${widget.ticket.quantity} Ticket(s)',
                        style: const TextStyle(
                          color: AppColors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: const TextStyle(color: AppColors.accent, fontSize: 14),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTicketCutout({required bool isLeft}) {
    return Container(
      height: 20,
      width: 10,
      decoration: BoxDecoration(
        color: AppColors.black, // Matches the scaffold background
        borderRadius: BorderRadius.horizontal(
          left: isLeft ? Radius.zero : const Radius.circular(10),
          right: isLeft ? const Radius.circular(10) : Radius.zero,
        ),
        border: Border(
          top: BorderSide(color: AppColors.lightAsh.withOpacity(0.2)),
          bottom: BorderSide(color: AppColors.lightAsh.withOpacity(0.2)),
          left: isLeft ? BorderSide.none : BorderSide(color: AppColors.lightAsh.withOpacity(0.2)),
          right: isLeft ? BorderSide(color: AppColors.lightAsh.withOpacity(0.2)) : BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildDashedDivider() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 8.0;
        const dashHeight = 1.0;
        final dashCount = (boxWidth / (2 * dashWidth)).floor();
        return Flex(
          direction: Axis.horizontal,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: dashHeight,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.lightAsh.withOpacity(0.3),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
