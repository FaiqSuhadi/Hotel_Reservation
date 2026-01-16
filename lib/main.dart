import 'package:flutter/material.dart';
// Local file picking removed to avoid Android build issues; use image URLs instead.

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hotel Reservation',
      home: const HotelScreen(),
      routes: {'/rooms': (context) => const RoomsScreen()},
    );
  }
}

/* ===========================
        HOTEL SCREEN
=========================== */

class HotelScreen extends StatefulWidget {
  const HotelScreen({super.key});

  @override
  State<HotelScreen> createState() => _HotelScreenState();
}

enum RoomView { city, mountain, sea }

class _HotelScreenState extends State<HotelScreen> {
  DateTime? _checkIn, _checkOut;
  double _adult = 1, _children = 0;
  final List<bool> _extras = [false, false, false, false];
  RoomView? _view;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Android ATC Hotel'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 189, 27, 146),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _heroImage(),
          const SizedBox(height: 16),
          _buildDateCard(),
          const SizedBox(height: 12),
          _buildGuestCard(),
          const SizedBox(height: 12),
          _buildExtrasCard(),
          const SizedBox(height: 12),
          _buildViewCard(),
          const SizedBox(height: 20),
          _buildCTAButton(),
        ],
      ),
    );
  }

  /* ---------- UI SECTIONS ---------- */

  Widget _heroImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        'https://www.shutterstock.com/image-photo/neon-sign-word-hotel-260nw-97042112.jpg',
        height: 360,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            height: 360,
            color: Colors.grey[200],
            child: const Center(child: CircularProgressIndicator()),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: 180,
            color: Colors.grey[200],
            child: const Center(child: Icon(Icons.broken_image, size: 48)),
          );
        },
      ),
    );
  }

  Widget _buildDateCard() {
    return _card(
      title: 'Dates',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _dateButton(
            'Check-in',
            _checkIn,
            (d) => setState(() => _checkIn = d),
          ),
          _dateButton(
            'Check-out',
            _checkOut,
            (d) => setState(() => _checkOut = d),
          ),
        ],
      ),
    );
  }

  Widget _buildGuestCard() {
    return _card(
      title: 'Guests',
      child: Column(
        children: [
          _sliderTile('Adults', _adult, 10, (v) => setState(() => _adult = v)),
          _sliderTile(
            'Children',
            _children,
            5,
            (v) => setState(() => _children = v),
          ),
        ],
      ),
    );
  }

  Widget _buildExtrasCard() {
    return _card(
      title: 'Extras',
      child: Column(
        children: [
          _checkTile('Breakfast (+10 MYR)', 0),
          _checkTile('Internet (+20 MYR)', 1),
          _checkTile('Parking (+30 MYR)', 2),
          _checkTile('Pool (+40 MYR)', 3),
        ],
      ),
    );
  }

  Widget _buildViewCard() {
    return _card(
      title: 'Room View',
      child: Column(
        children: RoomView.values.map((view) {
          return RadioListTile<RoomView>(
            title: Text(view.name.toUpperCase()),
            value: view,
            groupValue: _view,
            onChanged: (v) => setState(() => _view = v),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCTAButton() {
    return SizedBox(
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: () {
          Navigator.pushNamed(context, '/rooms');
        },
        child: const Text(
          'View Available Rooms',
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  Widget _maybeImage(
    String path, {
    double? height,
    double? width,
    BoxFit? fit,
  }) {
    // Local asset
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        height: height,
        width: width,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: height,
            width: width,
            color: Colors.grey[200],
            child: const Center(child: Icon(Icons.broken_image, size: 48)),
          );
        },
      );
    }

    // treat as network URL
    return Image.network(
      path,
      height: height,
      width: width,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          height: height,
          width: width,
          color: Colors.grey[200],
          child: const Center(child: CircularProgressIndicator()),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: height,
          width: width,
          color: Colors.grey[200],
          child: const Center(child: Icon(Icons.broken_image, size: 48)),
        );
      },
    );
  }

  Widget _card({required String title, required Widget child}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _dateButton(
    String label,
    DateTime? date,
    Function(DateTime?) onSelect,
  ) {
    return OutlinedButton.icon(
      icon: const Icon(Icons.calendar_today),
      label: Text(date == null ? label : date.toString().split(' ')[0]),
      onPressed: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime(2026, 12, 31),
        );
        onSelect(picked);
      },
    );
  }

  Widget _sliderTile(
    String label,
    double value,
    double max,
    Function(double) onChange,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${value.toInt()}'),
        Slider(
          min: 0,
          max: max,
          divisions: max.toInt(),
          value: value,
          onChanged: (v) => setState(() => onChange(v)),
        ),
      ],
    );
  }

  Widget _checkTile(String title, int index) {
    return CheckboxListTile(
      title: Text(title),
      value: _extras[index],
      onChanged: (v) => setState(() => _extras[index] = v!),
    );
  }
}

/* ===========================
        ROOMS SCREEN
=========================== */

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key});

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class RoomType {
  String name;
  String image;
  String description;
  bool expanded;

  RoomType(this.name, this.image, this.description, {this.expanded = false});
}

class _RoomsScreenState extends State<RoomsScreen> {
  final List<RoomType> rooms = [
    RoomType(
      'Double',
      'data:image/jpeg;base64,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',
      'Two single beds',
    ),
    RoomType(
      'King',
      'data:image/jpeg;base64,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',
      'One king size bed',
    ),
    RoomType(
      'Family',
      'data:image/jpeg;base64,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',
      'One king bed and one single bed',
    ),
  ];

  // Local file picking removed. Use `_setImageUrlForRoom` to set an online image URL.

  Future<void> _setImageUrlForRoom(BuildContext context, RoomType room) async {
    final controller = TextEditingController(text: room.image);
    final saved = await showDialog<bool?>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Set Image URL'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'https://example.com/image.jpg',
            ),
            keyboardType: TextInputType.url,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (saved == true && controller.text.isNotEmpty) {
      setState(() {
        room.image = controller.text.trim();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rooms'), backgroundColor: Colors.amber),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ExpansionPanelList(
            expansionCallback: (index, isExpanded) {
              setState(() => rooms[index].expanded = !isExpanded);
            },
            children: rooms.map((room) {
              return ExpansionPanel(
                isExpanded: room.expanded,
                headerBuilder: (_, __) => ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(
                      room.image,
                      height: 50,
                      width: 70,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          height: 50,
                          width: 70,
                          color: Colors.grey[200],
                          child: const Center(
                            child: SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 50,
                          width: 70,
                          color: Colors.grey[200],
                          child: const Center(child: Icon(Icons.broken_image)),
                        );
                      },
                    ),
                  ),
                  title: Text(room.name),
                  subtitle: Text(
                    room.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _roomImage(room.image),
                      const SizedBox(height: 10),
                      Text(room.description),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => _setImageUrlForRoom(context, room),
                            icon: const Icon(Icons.link),
                            label: const Text('Set Image URL'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            onPressed: () {
                              setState(() {
                                // reset to default network image (example)
                                if (room.name.toLowerCase() == 'double') {
                                  room.image =
                                      'https://picsum.photos/id/1018/800/450';
                                } else if (room.name.toLowerCase() == 'king') {
                                  room.image =
                                      'https://picsum.photos/id/1015/800/450';
                                } else {
                                  room.image =
                                      'https://picsum.photos/id/1025/800/450';
                                }
                              });
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Reset'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: () {}, child: const Text('Next')),
        ],
      ),
    );
  }

  Widget _roomImage(String image) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8.0),
      child: _maybeImage(
        image,
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }
}

Widget _maybeImage(String path, {double? height, double? width, BoxFit? fit}) {
  // If the path looks like an asset path, try loading asset first and fall
  // back to a network placeholder on error. Otherwise load network image.
  if (path.startsWith('assets/')) {
    return Image.asset(
      path,
      height: height,
      width: width,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        // fallback placeholder network image
        return Image.network(
          'https://picsum.photos/800/450?random=${path.hashCode}',
          height: height,
          width: width,
          fit: fit,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              height: height,
              width: width,
              color: Colors.grey[200],
              child: const Center(child: CircularProgressIndicator()),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              height: height,
              width: width,
              color: Colors.grey[200],
              child: const Center(child: Icon(Icons.broken_image, size: 48)),
            );
          },
        );
      },
    );
  }

  // treat as network URL
  return Image.network(
    path,
    height: height,
    width: width,
    fit: fit,
    loadingBuilder: (context, child, loadingProgress) {
      if (loadingProgress == null) return child;
      return Container(
        height: height,
        width: width,
        color: Colors.grey[200],
        child: const Center(child: CircularProgressIndicator()),
      );
    },
    errorBuilder: (context, error, stackTrace) {
      return Container(
        height: height,
        width: width,
        color: Colors.grey[200],
        child: const Center(child: Icon(Icons.broken_image, size: 48)),
      );
    },
  );
}
