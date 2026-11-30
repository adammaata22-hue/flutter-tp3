import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:resachev_client/screens/affichage.dart';
import 'package:resachev_client/services/api/gestionUsr/usr_api.dart';
import 'package:resachev_client/widgets/appbar.dart';

// Écran de saisie du code de double authentification
class TwoFaUser extends StatefulWidget {
  final String email;

  const TwoFaUser({super.key, required this.email});

  @override
  State<TwoFaUser> createState() => _TwoFaUserState();
}

class _TwoFaUserState extends State<TwoFaUser> {
  // Un contrôleur et un focus pour chacune des 6 cases
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  // Envoie le code saisi à l'API
  void _validerCode() async {
    String code = _controllers.map((c) => c.text).join();

    if (code.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir les 6 chiffres du code'),
        ),
      );
      return;
    }

    final result = await UsrApi().verifyUser(widget.email, code);
    if (!mounted) return;

    if (result != null && result['ok'] == true) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const PageLogP()),
      );
    } else {
      final message = result?['message'] ?? 'Code invalide ou expiré.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  // Construit une case du code
  Widget _caseCode(int index) {
    return Container(
      width: 45,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(
          counterText: '',
          border: OutlineInputBorder(),
        ),
        onChanged: (value) {
          // Passe à la case suivante
          if (value.isNotEmpty && index < 5) {
            _focusNodes[index + 1].requestFocus();
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppBarPrincipal(title: 'Code d\'authentification'),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(6, (index) => _caseCode(index)),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _validerCode,
              child: const Text('Valider'),
            ),
          ],
        ),
      ),
    );
  }
}
