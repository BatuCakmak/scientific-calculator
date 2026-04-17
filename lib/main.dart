import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Scientific Calculator',
      theme: ThemeData.dark(),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String userInput = "";
  String result = "0";

  void buttonPressed(String text) {
    setState(() {
      if (text == "C") {
        userInput = "";
        result = "0";
      } else if (text == "DEL") {
        if (userInput.isNotEmpty) {
          userInput = userInput.substring(0, userInput.length - 1);
        }
      } else if (text == "=") {
        calculate();
      } else {
        userInput += text;
      }
    });
  }

  void calculate() {
    try {
      // Çarpma ve bölme işaretlerini, paketin anlayacağı yıldız ve slash işaretlerine çeviriyoruz.
      String finalInput = userInput.replaceAll('×', '*').replaceAll('÷', '/');
      
      Parser p = Parser();
      Expression exp = p.parse(finalInput);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);
      
      setState(() {
        // Eğer sonuç tam sayı ise (örneğin 5.0) .0 kısmını atarak sadece sayıyı göster.
        if (eval % 1 == 0) {
          result = eval.toInt().toString();
        } else {
          // Değilse virgülden sonra en fazla 4 basamak göster.
          result = eval.toStringAsFixed(4);
        }
      });
    } catch (e) {
      setState(() {
        result = "Hata";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scientific Calculator'),
        backgroundColor: Colors.black,
      ),
      body: Column(
        children: [
          // --- EKRAN KISMI ---
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.all(20),
              alignment: Alignment.bottomRight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    userInput,
                    style: const TextStyle(fontSize: 28, color: Colors.white70),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    result,
                    style: const TextStyle(
                        fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          
          // --- TUŞ TAKIMI KISMI ---
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  buildButtonRow(["sin(", "cos(", "tan(", "log("], const Color(0xFF5C7A89)),
                  buildButtonRow(["sqrt(", "^", "(", ")"], const Color(0xFF5C7A89)),
                  buildButtonRow(["7", "8", "9", "÷"], const Color(0xFF333333), operatorColor: const Color(0xFFF29C1F)),
                  buildButtonRow(["4", "5", "6", "×"], const Color(0xFF333333), operatorColor: const Color(0xFFF29C1F)),
                  buildButtonRow(["1", "2", "3", "-"], const Color(0xFF333333), operatorColor: const Color(0xFFF29C1F)),
                  buildButtonRow(["0", ".", "DEL", "+"], const Color(0xFF333333), operatorColor: const Color(0xFFF29C1F)),
                  
                  // En alt satır (C ve = tuşları diğerlerinden daha geniş)
                  Expanded(
                    child: Row(
                      children: [
                        CustomButton(text: "C", color: const Color(0xFFE74C3C), flex: 2, onTap: buttonPressed),
                        CustomButton(text: "=", color: const Color(0xFF2ECC71), flex: 2, onTap: buttonPressed),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Satırları pratik bir şekilde oluşturmak için yazdığımız yardımcı fonksiyon.
  Widget buildButtonRow(List<String> buttons, Color baseColor, {Color? operatorColor}) {
    return Expanded(
      child: Row(
        children: buttons.map((text) {
          // Eğer tuş operatör ise (÷, ×, -, +, DEL) ve operatorColor belirtilmişse o rengi kullan.
          Color btnColor = (text == "÷" || text == "×" || text == "-" || text == "+" || text == "DEL") 
              ? (text == "DEL" ? const Color(0xFFE74C3C) : operatorColor!) 
              : baseColor;
          
          return CustomButton(text: text, color: btnColor, flex: 1, onTap: buttonPressed);
        }).toList(),
      ),
    );
  }
}

// Tüm butonların temelini oluşturan, tekrar kullanılabilir Custom Widget.
class CustomButton extends StatelessWidget {
  final String text;
  final Color color;
  final int flex;
  final Function(String) onTap;

  const CustomButton({
    super.key,
    required this.text,
    required this.color,
    required this.flex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: InkWell(
          onTap: () => onTap(text),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: text == "DEL" 
                  ? const Icon(Icons.backspace_outlined, color: Colors.white)
                  : Text(
                      text,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}