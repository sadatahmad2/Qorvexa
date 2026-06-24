import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:brandsip/theme/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BottleCustomizationFlow extends StatefulWidget {
  const BottleCustomizationFlow({super.key});

  @override
  State<BottleCustomizationFlow> createState() => _BottleCustomizationFlowState();
}

class _BottleCustomizationFlowState extends State<BottleCustomizationFlow> {
  int _currentStep = 0;
  String _selectedSize = '500ml';
  String _selectedShape = 'Circular Elite';
  final Color _selectedColor = Colors.blue;
  
  List<Map<String, dynamic>> _products = [];
  bool _isLoading = true;

  final List<String> _steps = ['Size', 'Shape', 'Label'];

  double _rotationX = 0.0;
  double _rotationY = 0.0;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    try {
      final data = await Supabase.instance.client.from('products').select();
      setState(() {
        _products = List<Map<String, dynamic>>.from(data);
        if (_products.isNotEmpty) {
          _selectedSize = _products.first['size'] as String;
        }
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      debugPrint('Error fetching products: $e');
    }
  }

  String _getPrice() {
    if (_products.isEmpty) return '₹--.--';
    final product = _products.firstWhere((p) => p['size'] == _selectedSize, orElse: () => _products.first);
    final price = (product['price'] as num).toDouble();
    return '₹${price.toStringAsFixed(2)}';
  }

  String _getCreationStageImage() {
    bool isCircular = _selectedShape == 'Circular Elite';
    if (_currentStep <= 1) {
      // Shape selection: Body only
      return isCircular ? 'assets/circular_body.png' : 'assets/square_body.png';
    } else {
      // Final Label: 3D Overview
      return isCircular ? 'assets/circular_3d.png' : 'assets/square_3d.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background Glows
          Positioned(
            top: 100,
            left: -50,
            child: _AmbientGlow(color: _selectedColor.withValues(alpha: 0.2)),
          ),

          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                _buildProgressIndicator(),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        _buildControls(),
                        _buildBottlePreview(),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
                _buildBottomBar(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white10),
              ),
              child: const Icon(LucideIcons.arrowLeft, size: 20, color: Colors.white),
            ),
          ),
          const SizedBox(width: 20),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Design Studio',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.silver),
              ),
              Text(
                'Crafting your signature bottle',
                style: TextStyle(fontSize: 12, color: Colors.white38),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: List.generate(_steps.length, (index) {
          return Expanded(
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: _currentStep >= index ? AppColors.primary : Colors.white10,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                if (index < _steps.length - 1)
                  Expanded(
                    child: Container(
                      height: 1,
                      color: _currentStep > index ? AppColors.primary : Colors.white10,
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBottlePreview() {
    return GestureDetector(
      onPanUpdate: (details) {
        if (_currentStep == 2) { // Only rotate in Label step
          setState(() {
            _rotationY += details.delta.dx * 0.01;
            _rotationX -= details.delta.dy * 0.01;
          });
        }
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Ambient Light Effect
          Container(
            width: 200,
            height: 400,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _selectedColor.withValues(alpha: 0.1),
                  blurRadius: 100,
                  spreadRadius: 50,
                ),
              ],
            ),
          ),
          
          // Realistic Bottle Image with 3D Transform
          Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001) // perspective
              ..rotateX(_rotationX)
              ..rotateY(_rotationY),
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Image.asset(
                  _getCreationStageImage(),
                  height: 450,
                  fit: BoxFit.contain,
                ).animate(key: ValueKey(_currentStep.toString() + _selectedShape))
                 .fadeIn()
                 .scale(begin: const Offset(0.9, 0.9), curve: Curves.easeOutBack),
                
              ],
            ),
          ),

          if (_currentStep == 2)
            const Positioned(
              bottom: 0,
              child: Text(
                'ROTATE TO VIEW 360°',
                style: TextStyle(fontSize: 10, color: Colors.white24, letterSpacing: 1),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _steps[_currentStep].toUpperCase(),
            style: const TextStyle(fontSize: 12, letterSpacing: 2, color: AppColors.primary, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          _buildStepContent(),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0: // Size
        if (_isLoading) return const Center(child: CircularProgressIndicator());
        final sizes = _products.map((p) => p['size'] as String).toList();
        return _buildOptionList(sizes.isNotEmpty ? sizes : ['500ml', '1L', '2L'], (val) => setState(() => _selectedSize = val), _selectedSize);
      case 1: // Shape
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOptionList(['Circular Elite', 'Square Signature'], (val) => setState(() => _selectedShape = val), _selectedShape),
            const SizedBox(height: 20),
            const Text(
              'BOTTLE OVERVIEW',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 2,
                fontWeight: FontWeight.bold,
                color: Colors.white24,
              ),
            ),
            const SizedBox(height: 40),
          ],
        );
      case 2: // Label
        return Column(
          children: [
            _buildActionCard(LucideIcons.upload, 'Upload Logo', 'PNG, SVG supported'),
            const SizedBox(height: 16),
            _buildActionCard(LucideIcons.type, 'Add Text', 'Business name & tagline'),
            const SizedBox(height: 16),
            _buildActionCard(LucideIcons.wand2, 'AI Suggestions', 'Generate labels with AI'),
          ],
        );
      default:
        return Container();
    }
  }

  Widget _buildOptionList(List<String> options, Function(String) onSelect, String selected) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: options.length,
      itemBuilder: (context, index) {
        final bool isActive = selected == options[index];
        return GestureDetector(
          onTap: () => onSelect(options[index]),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: isActive ? AppColors.primary.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isActive ? AppColors.primary : Colors.white10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    options[index],
                    style: TextStyle(
                      color: isActive ? Colors.white : Colors.white60,
                      fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isActive) const Icon(LucideIcons.checkCircle2, color: AppColors.primary, size: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionCard(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), overflow: TextOverflow.ellipsis),
                Text(subtitle, style: const TextStyle(fontSize: 10, color: Colors.white38), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Estimate Cost', style: TextStyle(fontSize: 10, color: Colors.white38)),
              Text(
                '${_getPrice()} / bottle',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.silver),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: _isLoading ? null : () async {
              if (_currentStep < _steps.length - 1) {
                setState(() => _currentStep++);
              } else {
                setState(() => _isLoading = true);
                try {
                  final priceStr = _getPrice().replaceAll('₹', '');
                  final totalAmount = double.tryParse(priceStr) ?? 0.0;
                  final orderNum = 'QR-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
                  
                  await Supabase.instance.client.from('orders').insert({
                    'order_number': orderNum,
                    'total_amount': totalAmount,
                    'bottle_size': _selectedSize,
                    'bottle_shape': _selectedShape,
                    'status': 'pending',
                  });
                  
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Order Submitted Successfully!')),
                    );
                    Navigator.pop(context);
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                } finally {
                  if (mounted) setState(() => _isLoading = false);
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: _isLoading 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                : Text(_currentStep < _steps.length - 1 ? 'Next Step' : 'Confirm Order'),
          ),
        ],
      ),
    );
  }
}

class _AmbientGlow extends StatelessWidget {
  final Color color;
  const _AmbientGlow({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 400,
      height: 400,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color,
            blurRadius: 150,
            spreadRadius: 50,
          ),
        ],
      ),
    );
  }
}
