import 'package:flutter/material.dart';

class RideOptionTile extends StatefulWidget {
  final String title;
  final String subtitle;
  final String image;
  final bool selected;
  final bool large;
  final VoidCallback onTap;

  const RideOptionTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.selected,
    required this.onTap,
    this.large = false,
  });

  @override
  State<RideOptionTile> createState() => _RideOptionTileState();
}

class _RideOptionTileState extends State<RideOptionTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: _pressed ? .97 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: widget.selected
                  ? const Color(0xFFFD8A37)
                  : Colors.grey.shade200,
              width: widget.selected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.05),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: widget.large ? _buildLargeCard() : _buildSmallCard(),
        ),
      ),
    );
  }

  Widget _buildLargeCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),

          const SizedBox(height: 6),

          SizedBox(
            width: 140,
            child: Text(
              widget.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                height: 1.3,
              ),
            ),
          ),

          const Spacer(),

          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Image.asset(widget.image, fit: BoxFit.contain),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),

          const Spacer(),

          Align(
            alignment: Alignment.bottomRight,
            child: Image.asset(widget.image, width: 70, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }
}
