import 'package:bebek_takip/providers/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ShoppingListPage extends ConsumerStatefulWidget {
  const ShoppingListPage({super.key});

  @override
  ConsumerState<ShoppingListPage> createState() => _ShoppingListPageState();
}

class _ShoppingListPageState extends ConsumerState<ShoppingListPage> {
  late Box<bool> _shoppingBox;
  bool _isInitialized = false;

  final Map<String, List<String>> _categories = {
    'Giyim ve Tekstil Ürünleri': [
      'Zıbın (Body): En az 6-8 adet, uzun ve kısa kollu seçenekler',
      'Tulum: Bebeğin rahat edebileceği 5-6 adet',
      'Uyku Tulumu veya Kundak: Yenidoğanların huzurlu uyuması için',
      'Çorap ve Eldiven: Minik elleri ve ayakları sıcak tutmak için',
      'Şapka: Başlarını sıcak tutmaya yardımcı olur',
      'Önlük: Beslenme sırasında kıyafetlerini korumak için',
      'Battaniye: Hafif ve pamuklu seçenekler',
    ],
    'Bebek Bezi ve Temizlik Ürünleri': [
      'Yenidoğan Bebek Bezi: İlk haftalar için en az 2-3 paket',
      'Islak Mendil: Hassas ciltlere uygun olanı tercih edilmeli',
      'Pamuk ve Ilık Su: Cilt tahrişini önlemek için doğal temizlik',
      'Bebek Şampuanı ve Sabunu: Organik ve parfümsüz olmalı',
      'Bebek Yağı veya Losyon: Cildi nemlendirmek için',
      'Tırnak Makası veya Törpü: Güvenli kesim için bebeklere özel olmalı',
    ],
    'Beslenme Ürünleri': [
      'Biberon ve Emzik: Anne sütü alıyorsa bile yedekte bulunmalı',
      'Göğüs Pompası: Süt sağma ihtiyacı olursa',
      'Göğüs Pedi: Emziren anneler için gerekli',
      'Mama Önlüğü: Kıyafetleri temiz tutmak için',
      'Biberon Temizleme Fırçası: Hijyen için önemli',
    ],
    'Uyku ve Oda Düzeni': [
      'Beşik veya Park Yatak: Güvenli bir uyku alanı için',
      'Bebek Yatağı ve Nevresim Takımı: Yumuşak ve doğal kumaşlardan',
      'Gece Lambası: Gece emzirme ve alt değiştirme için',
      'Bebek Monitörü: Bebeğinizi uzaktan takip edebilmek için',
    ],
    'Taşıma ve Dış Mekan İhtiyaçları': [
      'Bebek Arabası: Hafif ve pratik bir model tercih edilmeli',
      'Oto Koltuğu: Araç güvenliği için zorunlu',
      'Kanguru veya Sling: Bebeği taşımayı kolaylaştıran alternatifler',
      'Bebek Çantası: Tüm temel eşyaları taşımak için geniş ve kullanışlı olmalı',
    ],
    'Banyo ve Bakım Ürünleri': [
      'Bebek Küveti: Ergonomik ve rahat olmalı',
      'Banyo Süngeri: Hassas ciltleri tahriş etmeyen yumuşak sünger',
      'Bebek Şampuanı ve Sabunu: Dermatolojik olarak test edilmiş olmalı',
      'Havlu: Bebeğin cildine zarar vermeyen yumuşak pamuklu havlu',
    ],
  };

  @override
  void initState() {
    super.initState();
    _initHive();
  }

  Future<void> _initHive() async {
    _shoppingBox = await Hive.openBox<bool>('shoppingBox');
    if (mounted) {
      setState(() {
        _isInitialized = true;
      });
    }
  }

  double _getCompletionProgress() {
    if (!_isInitialized) return 0.0;
    int total = 0;
    int checked = 0;
    _categories.forEach((_, items) {
      total += items.length;
      for (var item in items) {
        if (_shoppingBox.get(item, defaultValue: false)!) {
          checked++;
        }
      }
    });
    return total == 0 ? 0.0 : checked / total;
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    return ValueListenableBuilder(
      valueListenable: _shoppingBox.listenable(),
      builder: (context, Box<bool> box, _) {
        final progress = _getCompletionProgress();
        final themeColor = ref.watch(themeProvider);

        return Container(
          color: Colors.grey[50],
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [themeColor.withAlpha(200), themeColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: themeColor.withAlpha(80),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Hazırlık Durumu',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '%${(progress * 100).toInt()}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                          minHeight: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ..._categories.entries.map((entry) => SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    sliver: SliverToBoxAdapter(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ExpansionTile(
                          leading: _getCategoryIcon(entry.key),
                          title: Text(
                            entry.key,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          childrenPadding: const EdgeInsets.only(bottom: 8),
                          children: entry.value.map((item) {
                            final isChecked = box.get(item, defaultValue: false)!;
                            return CheckboxListTile(
                              value: isChecked,
                              onChanged: (val) {
                                box.put(item, val ?? false);
                              },
                              title: Text(
                                item.split(':').first,
                                style: TextStyle(
                                  decoration: isChecked ? TextDecoration.lineThrough : null,
                                  color: isChecked ? Colors.grey : Colors.black87,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: item.contains(':')
                                  ? Text(
                                      item.split(':').last.trim(),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isChecked ? Colors.grey[400] : Colors.grey[600],
                                      ),
                                    )
                                  : null,
                              activeColor: Colors.teal,
                              checkboxShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              controlAffinity: ListTileControlAffinity.leading,
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  )),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        );
      },
    );
  }

  Widget _getCategoryIcon(String category) {
    IconData icon;
    Color color;
    switch (category) {
      case 'Giyim ve Tekstil Ürünleri': icon = Icons.checkroom_rounded; color = Colors.blue; break;
      case 'Bebek Bezi ve Temizlik Ürünleri': icon = Icons.clean_hands_rounded; color = Colors.green; break;
      case 'Beslenme Ürünleri': icon = Icons.restaurant_rounded; color = Colors.orange; break;
      case 'Uyku ve Oda Düzeni': icon = Icons.bedtime_rounded; color = Colors.purple; break;
      case 'Taşıma ve Dış Mekan İhtiyaçları': icon = Icons.directions_car_rounded; color = Colors.red; break;
      case 'Banyo ve Bakım Ürünleri': icon = Icons.bathtub_rounded; color = Colors.cyan; break;
      default: icon = Icons.shopping_bag_rounded; color = Colors.teal;
    }
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, color: color, size: 24),
    );
  }
}
