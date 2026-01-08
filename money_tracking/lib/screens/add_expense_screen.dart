import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/expense.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expenseToEdit;
  
  const AddExpenseScreen({
    super.key,
    this.expenseToEdit,
  });

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String _selectedCategory = 'Makanan';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  bool _isLoading = false;
  bool _isEditMode = false;

  List<Map<String, dynamic>> categories = [
    {
      'name': 'Makanan',
      'icon': Icons.restaurant_rounded,
      'color': Color(0xFFFF9A8B),
    },
    {
      'name': 'Transportasi',
      'icon': Icons.directions_car_rounded,
      'color': Color(0xFF6C63FF),
    },
    {
      'name': 'Belanja',
      'icon': Icons.shopping_bag_rounded,
      'color': Color(0xFF4ECDC4),
    },
    {
      'name': 'Hiburan',
      'icon': Icons.movie_rounded,
      'color': Color(0xFFFFD166),
    },
    {
      'name': 'Kesehatan',
      'icon': Icons.medical_services_rounded,
      'color': Color(0xFFEF476F),
    },
    {
      'name': 'Pendidikan',
      'icon': Icons.school_rounded,
      'color': Color(0xFF36D1DC),
    },
    {
      'name': 'Tagihan',
      'icon': Icons.receipt_rounded,
      'color': Color(0xFFA78BFA),
    },
    {
      'name': 'Lainnya',
      'icon': Icons.more_horiz_rounded,
      'color': Color(0xFF9CA3AF),
    },
  ];

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.expenseToEdit != null;
    
    if (_isEditMode && widget.expenseToEdit != null) {
      _amountController.text = widget.expenseToEdit!.amount.toString();
      _descriptionController.text = widget.expenseToEdit!.description;
      _selectedCategory = widget.expenseToEdit!.category;
      
      // Parse date from string
      final dateParts = widget.expenseToEdit!.date.split('/');
      if (dateParts.length == 3) {
        _selectedDate = DateTime(
          int.parse(dateParts[2]),
          int.parse(dateParts[1]),
          int.parse(dateParts[0]),
        );
      }
      
      // Parse time from string
      final timeParts = widget.expenseToEdit!.time.split(':');
      if (timeParts.length == 2) {
        _selectedTime = TimeOfDay(
          hour: int.parse(timeParts[0]),
          minute: int.parse(timeParts[1]),
        );
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  // Di add_expense_screen.dart - fungsi _saveExpense()

Future<void> _saveExpense() async {
  if (_formKey.currentState!.validate()) {
    setState(() {
      _isLoading = true;
    });

    try {
      final dbHelper = DatabaseHelper();
      final amount = double.parse(_amountController.text);
      
      // Format tanggal
      final formattedDate = '${_selectedDate.day.toString().padLeft(2, '0')}/'
          '${_selectedDate.month.toString().padLeft(2, '0')}/'
          '${_selectedDate.year}';
      
      final formattedTime = '${_selectedTime.hour.toString().padLeft(2, '0')}:'
          '${_selectedTime.minute.toString().padLeft(2, '0')}';

      if (_isEditMode && widget.expenseToEdit != null) {
        // EDIT MODE: Gunakan ID yang sudah ada
        final expense = Expense(
          id: widget.expenseToEdit!.id,
          amount: amount,
          category: _selectedCategory,
          description: _descriptionController.text.trim(),
          date: formattedDate,
          time: formattedTime,
        );
        await dbHelper.updateExpense(expense);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Pengeluaran berhasil diupdate'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        // ADD MODE: JANGAN set id, biarkan database generate auto
        final expense = Expense(
          id: 0, // Database akan generate ID otomatis
          amount: amount,
          category: _selectedCategory,
          description: _descriptionController.text.trim(),
          date: formattedDate,
          time: formattedTime,
        );
        await dbHelper.insertExpense(expense);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Pengeluaran berhasil ditambahkan'),
            backgroundColor: Colors.green,
          ),
        );
      }

      Navigator.pop(context, true);
    } catch (e) {
      print('Error saving expense: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Pengeluaran' : 'Tambah Pengeluaran'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check_rounded),
            onPressed: _isLoading ? null : _saveExpense,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF6C63FF),
              ),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Amount Input
                      TextFormField(
                        controller: _amountController,
                        decoration: InputDecoration(
                          labelText: 'Jumlah (Rp)',
                          prefixIcon: const Icon(
                            Icons.attach_money_rounded,
                            color: Color(0xFF6C63FF),
                          ),
                          hintText: 'Contoh: 50000',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Jumlah tidak boleh kosong';
                          }
                          final amount = double.tryParse(value);
                          if (amount == null || amount <= 0) {
                            return 'Masukkan jumlah yang valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      // Description Input
                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Deskripsi',
                          prefixIcon: Icon(
                            Icons.description_rounded,
                            color: Color(0xFF6C63FF),
                          ),
                          hintText: 'Contoh: Makan siang di restoran',
                        ),
                        maxLines: 2,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Deskripsi tidak boleh kosong';
                          }
                          if (value.trim().length < 3) {
                            return 'Deskripsi minimal 3 karakter';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      // Category Selection
                      const Text(
                        'Kategori',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF333333),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: categories.map((category) {
                          bool isSelected = _selectedCategory == category['name'];
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedCategory = category['name'] as String;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? category['color'] as Color
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? category['color'] as Color
                                      : const Color(0xFFE0E0E0),
                                  width: isSelected ? 2 : 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 5,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    category['icon'] as IconData,
                                    color: isSelected
                                        ? Colors.white
                                        : const Color(0xFF777777),
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    category['name'] as String,
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : const Color(0xFF333333),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),

                      // Date & Time Selection
                      const Text(
                        'Tanggal & Waktu',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF333333),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          // Date Picker
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _selectDate(context),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFE0E0E0)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_rounded,
                                      color: Color(0xFF6C63FF),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Color(0xFF333333),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Time Picker
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _selectTime(context),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFE0E0E0)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.access_time_rounded,
                                      color: Color(0xFF6C63FF),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      _selectedTime.format(context),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Color(0xFF333333),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),

                      // Save Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _saveExpense,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6C63FF),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation(Colors.white),
                                  ),
                                )
                              : Text(
                                  _isEditMode ? 'Update Pengeluaran' : 'Simpan Pengeluaran',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}