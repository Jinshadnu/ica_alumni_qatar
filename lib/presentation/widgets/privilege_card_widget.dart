import 'package:flutter/material.dart';
import 'dart:math' as math;

class PrivilegeCardWidget extends StatelessWidget {
  const PrivilegeCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Colors from CSS
    const darkGreen = Color(0xFF0E3E3E);
    const lightGrey = Color(0xFFE0E0E0);
    const textDark = Color(0xFF4A4A4A);
    const textLight = Color(0xFFE0E0E0);

    // Constants for scaling
    const baseW = 405.0;
    const baseH = 238.63;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate scale to fit width
        final cardW = math.min(constraints.maxWidth, baseW);
        final scale = (cardW / baseW).clamp(0.0, 1.0);
        final cardH = baseH * scale;

        // Scaling helper
        double s(double v) => v * scale;

        return Center(
          child: Container(
            width: cardW,
            height: cardH,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(s(16)),
              border: Border.all(
                color: const Color(0xFFE0E0E0),
                width: s(1),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: s(15),
                  offset: Offset(0, s(8)),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(s(16)),
              child: Stack(
                children: [
                  // Layer 1: Dark Green Base (Covers Top Area)
                  Container(color: darkGreen),

                  // Layer 2: Light Grey Footer Wave (Covers Bottom Left & Bottom Right)
                  CustomPaint(
                    size: Size(cardW, cardH),
                    painter: _FooterWavePainter(color: lightGrey),
                  ),

                  // Layer 3: Main Content
                  Positioned.fill(
                    child: Stack(
                      children: [
                        // Header Block Area (Rect 59 & Rect 60)
                        Positioned(
                          width: s(185),
                          height: s(40),
                          child: Stack(
                            children: [
                              // Rectangle 59 (Main Title Box)
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: lightGrey,
                                    borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(s(10)),
                                      topRight: Radius.circular(s(2)), // Slight soften
                                      bottomRight: Radius.circular(s(2)),
                                    ),
                                    boxShadow: [
                                       BoxShadow(
                                         color: Colors.black26, 
                                         blurRadius: s(4), 
                                         offset: Offset(s(2), s(2))
                                       )
                                    ],
                                  ),
                                ),
                              ),
                              // Rectangle 60 (Accent Strip)
                              Positioned(
                                left: s(1),
                                bottom: s(2), 
                                width: s(180),
                                height: s(5),
                                child: Container(
                                  color: const Color(0xFFACA3A3),
                                ),
                              ),
                              // Title Text
                              Center(
                                child: Text(
                                  'Privilege Card',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: s(16),
                                    fontWeight: FontWeight.w900,
                                    fontStyle: FontStyle.italic,
                                    color: textDark, // Dark text on Grey
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Validity (Top Right - On Dark Green)
                        Positioned(
                          right: s(24),
                          top: s(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Card Validity',
                                style: TextStyle(
                                  color: textLight.withOpacity(0.8),
                                  fontSize: s(10),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: s(2)),
                              Text(
                                'Expired',
                                style: TextStyle(
                                  color: textLight,
                                  fontSize: s(18),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Name (Floating Left - On Dark Green, below Title)
                        Positioned(
                          left: s(24),
                          top: s(50), 
                          child: Text(
                            'Abdul Lathief Ali Mohamed',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              color: textLight, // Light text on Green
                              fontSize: s(14),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),

                        // Middle Section: Photo & Details
                        Positioned(
                          left: s(17),
                          top: s(80),
                          right: 0,
                          bottom: s(40),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Photo
                              Column(
                                children: [
                                  Container(
                                    width: s(70),
                                    height: s(80),
                                    decoration: BoxDecoration(
                                      color: lightGrey,
                                      borderRadius: BorderRadius.circular(s(10)),
                                      border: Border.all(
                                        color: lightGrey,
                                        width: s(2),
                                      ),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(s(8)),
                                      child: Image.asset(
                                        'assets/images/profile_image.jpg',
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(width: s(16)),

                              // Details (Left side - Light text on Dark Green)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildDetailRow('Reg. No', 'ICAAQ/0001', s, color: textLight),
                                  SizedBox(height: s(6)),
                                  _buildDetailRow('QID', '28035604577', s, color: textLight),
                                  SizedBox(height: s(6)),
                                  _buildDetailRow('DOB', '17/10/1980', s, color: textLight),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Contact Details (Bottom Right - Dark Text on Light Grey Wave)
                        Positioned(
                          right: s(16),
                          bottom: s(60),
                          width: s(140),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildContactRow(
                                  Icons.phone_iphone, '55949279', s, textDark),
                              SizedBox(height: s(4)),
                              _buildContactRow(
                                  Icons.email_outlined, 'jasimaloor@gmail.com', s, textDark),
                              SizedBox(height: s(4)),
                              _buildContactRow(
                                  Icons.bloodtype, 'Blood Group : O-ve', s, textDark),
                            ],
                          ),
                        ),

                        // Footer Bar (Bottom - On Light Grey)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: s(45), // Increased height for barcode area
                          child: Row(
                            children: [
                              // Barcode Stripes area (Left - On Light Grey)
                              Expanded(
                                flex: 2,
                                child: Container(
                                  margin: EdgeInsets.only(left: s(24), bottom: s(10)),
                                  height: s(30),
                                  alignment: Alignment.centerLeft,
                                  child: CustomPaint(
                                    size: Size(s(150), s(30)), // Approx width
                                    painter: _BarcodePainter(color: Colors.black), // Dark barcode
                                  ),
                                ),
                              ),
                              // QR & Logo Area (Right - On Light Grey)
                              Expanded(
                                flex: 1,
                                child: Container(
                                  alignment: Alignment.centerRight,
                                  padding: EdgeInsets.only(right: s(10), bottom: s(5)),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      // QR code
                                      Icon(Icons.qr_code_2, size: s(30), color: Colors.black),
                                      SizedBox(width: s(8)),
                                      // Logo Container
                                      Container(
                                        padding: EdgeInsets.symmetric(horizontal: s(8), vertical: s(4)),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(s(8)),
                                          border: Border.all(color: darkGreen),
                                        ),
                                        child: Image.asset(
                                          'assets/images/ica_logo.jpg',
                                          height: s(20),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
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
      },
    );
  }

  Widget _buildDetailRow(String label, String value, Function(double) s, {required Color color}) {
    return Row(
      children: [
        SizedBox(
          width: s(50),
          child: Text(
            '$label :',
            style: TextStyle(
              fontSize: s(11),
              color: color.withOpacity(0.7),
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: s(12),
            color: color,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildContactRow(IconData icon, String text, Function(double) s, Color color) {
    return Row(
      children: [
        Icon(icon, size: s(12), color: color),
        SizedBox(width: s(6)),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: s(10),
              color: color,
              fontWeight: FontWeight.w600,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }
}

// Painters

class _FooterWavePainter extends CustomPainter {
  final Color color;
  _FooterWavePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    // Start Bottom Left
    path.moveTo(0, size.height);
    // Move up to Barcode Top Height (~25% of height from bottom = 75% height)
    path.lineTo(0, size.height * 0.72); 
    
    // Draw straight line for the Barcode area (Left side)
    // Go to about 45% width
    path.lineTo(size.width * 0.45, size.height * 0.72);
    
    // Curve UP to Contact Area height (~40% of height from top? No, Top of contact is ~35%?)
    // Actually, looking at Figma, the curve starts around the middle and goes up.
    // Let's aim for a smooth S-curve transition.
    
    path.cubicTo(
      size.width * 0.55, size.height * 0.72, // Control 1 (Flat continuation)
      size.width * 0.55, size.height * 0.35, // Control 2 (Steep rise)
      size.width * 0.70, size.height * 0.35, // End point (Top of Contact area)
    );
    
    // Continue to Right Edge
    path.lineTo(size.width, size.height * 0.35);
    
    // Down to Bottom Right
    path.lineTo(size.width, size.height);
    
    // Back to Start
    path.lineTo(0, size.height);
    
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BarcodePainter extends CustomPainter {
  final Color color;
  _BarcodePainter({this.color = Colors.black});
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    // Simulate barcodes
    final widths = [2.0, 1.5, 3.0, 1.0, 2.5, 4.0, 1.5, 2.0, 1.0, 3.0, 2.0, 1.0, 2.0];
    double x = 0;
    int i = 0;
    while (x < size.width) {
      double w = widths[i % widths.length];
      if (x + w > size.width) break;
      canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), paint);
      x += w + 2.0; 
      i++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
