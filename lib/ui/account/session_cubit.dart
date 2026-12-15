import 'package:flutter_bloc/flutter_bloc.dart';

class CustomerSession {
  const CustomerSession({required this.phone, this.name});

  final String phone;
  final String? name;
}

class SessionCubit extends Cubit<CustomerSession?> {
  SessionCubit() : super(null);

  bool start({
    required String phone,
    required String name,
    required bool acceptedPolicy,
    required bool acceptedConsent,
  }) {
    if (!acceptedPolicy || !acceptedConsent) return false;
    final normalized = phone.trim().replaceAll(RegExp(r'[\s()\-]'), '');
    if (!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(normalized)) return false;

    final displayName = name.trim();
    emit(
      CustomerSession(
        phone: normalized,
        name: displayName.isEmpty ? null : displayName,
      ),
    );
    return true;
  }

  void signOut() => emit(null);
}
