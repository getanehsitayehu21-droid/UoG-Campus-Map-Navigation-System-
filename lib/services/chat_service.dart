/**
 * Developed by DinkAdink Team in collaboration with Innovation Center
 * May 2018, Gondar, Ethiopia
 * 
 * DinkAdink Members:
 * 1. Getaneh Sintayehu  09 25 44 33 48
 * 2. Getaneh Desie      09 44 64 00 48
 * 3. Gedu Silamlak      09 49 71 14 84
 * 4. Gebre Maryam Difabaw 09 21 43 94 92
 * 5. Habtamu Belete     09 95 91 70 24
 */

import 'package:flutter/foundation.dart';

class ChatService {
  // Gemini AI ተወግዷል - አሁን በአገር ውስጥ (local) ሎጂክ ብቻ ይሰራል

  Future<String> getAiResponse(String message) async {
    String input = message.trim().toLowerCase();
    
    // 1. ሰላምታ (Greetings)
    if (input.contains("ሰላም") || input.contains("hi") || input.contains("selam") || input.contains("manesh") || input.contains("hi") || input.contains("hello") ||
        input.contains("ጤና ይስጥልኝ") || input.contains("እንደምን")) {
      return "ጤና ይስጥልኝ! እንኳን ወደ ጎንደር ዩኒቨርሲቲ ስማርት ረዳት በሰላም መጡ። ምን ላግዝዎት?";
    }
    
    // 2. ስራሽ ምንድነው? (Job Description)
    if (input.contains("ስራ") || input.contains("ምንድነው") || input.contains("mindn new tkmshi") || input.contains("min tseriyalesh") || input.contains("ምን ትሰሪያለሽ") || input.contains("ምንድን ነው ጥቅምሽ") || input.contains("who are you") ||
        input.contains("ምን ታደርጊያለሽ")) {
      return "እኔ የጎንደር ዩኒቨርሲቲ የካምፓስ ካርታ ረዳት ነኝ። ስለ ካምፓሶች መረጃ እሰጣለሁ እንዲሁም በካርታው ላይ አቅጣጫ እጠቁማለሁ።";
    }

    // 3. ማራኪ (Maraki)
    if (input.contains("ማራኪ") || input.contains("maraki")) {
      return "ማራኪ ካምፓስ የማህበራዊ ሳይንስ እና ቢዝነስ ትምህርቶች የሚሰጡበት ነው። ወደ ማራኪ ካምፓስ ልውሰድህ? [PROMPT_MARAKI]";
    }

    // 4. ፋሲል (Fasil)
    if (input.contains("ፋሲል") || input.contains("fasil")) {
      return "ፋሲል ካምፓስ የቴክኖሎጂ እና ኢንጂነሪንግ ትምህርቶች የሚሰጡበት ነው። ወደ ፋሲል ካምፓስ ልውሰድህ? [PROMPT_FASIL]";
    }

    // 5. ቴዎድሮስ (Tewodros)
    if (input.contains("ቴዎድሮስ") || input.contains("tewodros")) {
      return "ቴዎድሮስ (ዋናው) ካምፓስ የአስተዳደር ቢሮዎች፣ የተፈጥሮ ሳይንስ እና ግብርና ትምህርቶች የሚሰጡበት ነው። ወደ ቴዎድሮስ ካምፓስ ልውሰድህ? [PROMPT_TEWODROS]";
    }

    // 6. ጂሲ (GC - Medicine)
    if (input.contains("ጂሲ") || input.contains("gc") || input.contains("ሕክምና")) {
      return "ጂሲ ካምፓስ (Gondar College) የሕክምና እና የጤና ሳይንስ ትምህርቶች የሚሰጡበት ነው። ወደ ጂሲ ካምፓስ ልውሰድህ? [PROMPT_GC]";
    }

    // 7. ቴዳ (Teda - Agriculture)
    if (input.contains("ቴዳ") || input.contains("teda") || input.contains("ግብርና")) {
      return "ቴዳ ካምፓስ የግብርና እና የእንስሳት ሕክምና ትምህርቶች የሚሰጡበት ነው። ወደ ቴዳ ካምፓስ ልውሰድህ? [PROMPT_TEDA]";
    }

    // 8. አዎ/እሺ/ይሁን (Confirmation for Redirection)
    if (input == "አዎ" || input == "እሺ" || input == "አወ" || input == "awe" || input == "awo" || input == "wusejgn" || input == "ውሰጅኝ" || input == "yes" || input == "ok" ||
        input.contains("እሺ በቃ") || input.contains("እሺ") || input.contains("አወ") || input.contains("awo") || input.contains("wsejgn") || input.contains("ውሰጅኝ") || input.contains("መልካም") || input.contains("አድርሰኝ") ||
        input.contains("ይሁን") || input.contains("") || input.startsWith("አዎ")) {
      return "[CONFIRM_MOVE]";
    }

    // 9. ሌላ አጠቃላይ ምላሽ (Fallback)
    return "ይቅርታ፣ ያልከኝ አልገባኝም። ስለ ካምፓሶች (ማራኪ፣ ፋሲል፣ ቴዎድሮስ፣ ጂሲ፣ ቴዳ) መጠየቅ ትችላለህ። ለበለጠ መረጃ፦ https://uog.edu.et";
  }
}
