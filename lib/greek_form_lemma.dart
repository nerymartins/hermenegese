import 'library.dart';

/// Derives a Strong code for Greek words that carry no Strong number
/// (common in locally imported LXX modules, e.g. κατέκαμψαν, the aorist
/// of κάμπτω, tagged without a number). The word form and its morphology
/// tag (Robinson or Packard style) are reduced to a stem — stripping
/// preverbs, augment and personal/case endings — and matched against
/// the stems of the bundled Strong lemmas. Only a unique best match is
/// accepted, so the panel simply shows no meaning when the derivation
/// is uncertain, exactly as before.
class GreekFormLemmatizer {
  GreekFormLemmatizer(Map<String, dynamic> strongs) {
    strongs.forEach((number, entry) {
      if (entry is! List || entry.isEmpty || entry[0] is! String) return;
      final raw = entry[0] as String;
      final normalized = normalize(raw);
      final code = 'G${int.parse(number)}';
      if (_verbLike(normalized)) {
        final stem = _fold(_lemmaStem(normalized));
        _verbs.add((stem, code));
        _stemsByNumber[code.substring(1)] = stem;
        _byLemmaStem[stem] = code;
        _lemmaByStem[stem] = raw;
        // Irregular aorist/perfect stems whose lemma stem is not a
        // simple reduction (πίπτω -> πεσ-, ἔχω -> σχ-, βαίνω -> βη-/βα-).
        // Adding the alternate stem lets those conjugations match
        // directly, instead of guessing by consonant skeletons.
        for (final alternate in _alternateStems[stem] ?? const <String>[]) {
          _verbs.add((alternate, code));
        }
      } else {
        // Proper-name lemmas (capitalized in the source) and adverbs in
        // -ως are not used as derivation targets.
        if (RegExp(r'^\p{Lu}', unicode: true).hasMatch(raw)) return;
        if (normalized.endsWith('ωσ')) return;
        _nouns.add((_nounLemmaStem(normalized), code));
      }
    });
  }

  final List<(String, String)> _verbs = [];
  final List<(String, String)> _nouns = [];
  final Map<String, String> _stemsByNumber = {};
  final Map<String, String> _byLemmaStem = {};
  final Map<String, String> _lemmaByStem = {};

  /// Compound lemmas verified against external lexica (Wiktionary
  /// and LSJ) for preverb compounds absent from the bundled Strong
  /// index. Key: '<preverb>|<normalized base lemma>'.
  static const _insertedCompounds = <String, String>{
    'αμφι|βαλλω': 'αμφιβάλλω',
    'ανα|αιρω': 'αναἴρω',
    'ανα|ζεω': 'αναζέω',
    'ανα|καιω': 'ἀνακαίω',
    'ανα|καλεω': 'ἀνακαλέω',
    'ανα|κομιζω': 'ανακομίζω',
    'ανα|κρουω': 'ανακρούω',
    'ανα|λαμπω': 'αναλάμπω',
    'ανα|νευω': 'ανανεύω',
    'ανα|ξηραινω': 'αναξηραίνω',
    'ανα|πετομαι': 'αναπέτομαι',
    'ανα|πνεω': 'αναπνέω',
    'ανα|πτυω': 'αναπτύω',
    'ανα|συρω': 'ανασύρω',
    'ανα|σωζω': 'ανασώζω',
    'ανα|τικτω': 'ανατίκτω',
    'ανα|τρεχω': 'ανατρέχω',
    'ανα|φρασσω': 'αναφράσσω',
    'ανα|φυω': 'αναφύομαι',
    'αντι|γραφω': 'αντιγράφω',
    'αντι|δοκεω': 'αντιδοκέω',
    'αντι|ιστημι': 'ανθἵστημι',
    'αντι|κρινω': 'αντικρίνω',
    'αντι|μαρτυρομαι': 'αντιμαρτύρομαι',
    'αντι|ποιεω': 'ἀντιποιέω',
    'αντι|πολιτευομαι': 'αντιπολιτεύομαι',
    'αντι|πρασσω': 'αντιπράσσω',
    'αντι|στηριζω': 'αντιστηρίζω',
    'αντι|τιθημι': 'ἀντιτίθημι',
    'αντι|φωνεω': 'αντιφωνέω',
    'απο|βιαζω': 'αποβιάζω',
    'απο|δεσμευω': 'αποδεσμεύω',
    'απο|εστω': 'απἔστω',
    'απο|θαυμαζω': 'αποθαυμάζω',
    'απο|καθαιρω': 'αποκαθαίρω',
    'απο|καθαριζω': 'αποκαθαρίζω',
    'απο|καιω': 'αποκαίω',
    'απο|καλεω': 'αποκαλέω',
    'απο|κενοω': 'αποκενόω',
    'απο|κλαιω': 'αποκλαίω',
    'απο|κλαω': 'αποκλάω',
    'απο|κομιζω': 'αποκομίζω',
    'απο|κωλυω': 'ἀποκωλύω',
    'απο|μαρτυρομαι': 'απομαρτύρομαι',
    'απο|μεμφομαι': 'απομέμφομαι',
    'απο|μεριζω': 'απομερίζω',
    'απο|πνεω': 'αποπνέω',
    'απο|ποιεω': 'αποποιέω',
    'απο|πτυω': 'αποπτύω',
    'απο|σβεννυμι': 'ἀποσβέννυμι',
    'απο|σειω': 'αποσείω',
    'απο|σκοπεω': 'αποσκοπέω',
    'απο|στεγω': 'αποστέγω',
    'απο|συναγω': 'αποσυνάγω',
    'απο|τικτω': 'αποτίκτω',
    'απο|τρεχω': 'αποτρέχω',
    'απο|τυμπανιζω': 'αποτυμπανίζω',
    'απο|τυφλοω': 'αποτυφλόω',
    'απο|φημι': 'αποφημί',
    'δια|βουλευω': 'διαβουλεύω',
    'δια|γραφω': 'διαγράφω',
    'δια|δρασσομαι': 'διαδράσσομαι',
    'δια|κινδυνευω': 'διακινδυνεύω',
    'δια|κλεπτω': 'διακλέπτω',
    'δια|κομιζω': 'διακομίζω',
    'δια|κοπτω': 'διακόπτω',
    'δια|κρατεω': 'διακρατέω',
    'δια|κυπτω': 'διακύπτω',
    'δια|λαμβανω': 'διαλαμβάνω',
    'δια|μετρεω': 'διαμετρέω',
    'δια|παυω': 'διαπαύω',
    'δια|πεμπω': 'διαπέμπω',
    'δια|πετομαι': 'διαπέτομαι',
    'δια|πιπτω': 'διαπίπτω',
    'δια|πλατυνω': 'διαπλατύνω',
    'δια|πνεω': 'διαπνέω',
    'δια|ριπτω': 'διαῥίπτω',
    'δια|συρω': 'διασύρω',
    'δια|τιθημι': 'διατίθημι',
    'δια|τρεφω': 'διατρέφω',
    'δια|τρεχω': 'διατρέχω',
    'δια|φωτιζω': 'διαφωτίζω',
    'δια|ψευδομαι': 'διαψεύδομαι',
    'εκ|βιαζω': 'εκβιάζω',
    'εκ|γελαω': 'ἐκγελάω',
    'εκ|διδασκω': 'εκδιδάσκω',
    'εκ|ζεω': 'ἐκζέω',
    'εκ|θαυμαζω': 'εκθαυμάζω',
    'εκ|θεριζω': 'εκθερίζω',
    'εκ|θηλαζω': 'εκθηλάζω',
    'εκ|θλιβω': 'εκθλίβω',
    'εκ|καθαριζω': 'εκκαθαρίζω',
    'εκ|καθευδω': 'εκκαθεύδω',
    'εκ|καλεω': 'ἐκκαλέω',
    'εκ|καλυπτω': 'εκκαλύπτω',
    'εκ|κενοω': 'εκκενόω',
    'εκ|κραζω': 'εκκράζω',
    'εκ|κρουω': 'εκκρούω',
    'εκ|κυπτω': 'εκκύπτω',
    'εκ|λαμβανω': 'εκλαμβάνω',
    'εκ|μετρεω': 'εκμετρέω',
    'εκ|μισεω': 'εκμισέω',
    'εκ|παιδευω': 'εκπαιδεύω',
    'εκ|παιζω': 'εκπαίζω',
    'εκ|πετομαι': 'εκπέτομαι',
    'εκ|πιεζω': 'εκπιέζω',
    'εκ|πινω': 'ἐκπίνω',
    'εκ|πλυνω': 'εκπλύνω',
    'εκ|ποιεω': 'εκποιέω',
    'εκ|πολεμεω': 'εκπολεμέω',
    'εκ|πορθεω': 'εκπορθώ',
    'εκ|πριζω': 'εκπρίζω',
    'εκ|πυροω': 'εκπυρόω',
    'εκ|ριπτω': 'εκῥίπτω',
    'εκ|σπαω': 'εκσπάω',
    'εκ|στρατευομαι': 'εκστρατεύω',
    'εκ|συρω': 'εκσύρω',
    'εκ|τασσω': 'εκτάσσω',
    'εκ|τηκω': 'εκτήκω',
    'εκ|τιλλω': 'εκτίλλω',
    'εκ|τρωγω': 'εκτρώγω',
    'εκ|τυφλοω': 'ἐκτυφλόω',
    'εκ|φαινω': 'ἐκφαίνω',
    'εν|ακουω': 'ενἀκούω',
    'εν|αλλομαι': 'ενἅλλομαι',
    'εν|βαλλω': 'εμβάλλω',
    'εν|βλεπω': 'εμβλέπω',
    'εν|δεχομαι': 'ενδέχεται',
    'εν|διαβαλλω': 'ενδιαβάλλω',
    'εν|διατριβω': 'ενδιατρίβω',
    'εν|διδωμι': 'ενδίδω',
    'εν|εμεω': 'ἐμέω',
    'εν|εξουσιαζω': 'ενἐξουσιάζω',
    'εν|επω': 'ἐνέπω',
    'εν|καθημαι': 'εγκάθημαι',
    'εν|καιω': 'εγκαίω',
    'εν|καλεω': 'εγκαλέω',
    'εν|καρτερεω': 'εγκαρτερέω',
    'εν|κρυπτω': 'εγκρύπτω',
    'εν|παιζω': 'εμπαίζω',
    'εν|παιω': 'εμπαίω',
    'εν|πιμπρημι': 'εμπίμπρημι',
    'εν|πιπτω': 'εμπίπτω',
    'εν|πιστευω': 'εμπιστεύω',
    'εν|πλησσω': 'εμπλήσσω',
    'εν|πορευομαι': 'εμπορεύομαι',
    'εν|πυροω': 'εμπυρόω',
    'εν|σειω': 'ενσείω',
    'εν|τασσω': 'εντάσσω',
    'εν|τηκω': 'εντήκω',
    'εν|τιθημι': 'ἐντίθημι',
    'εν|φαινω': 'εμφαίνω',
    'εν|φυσιοω': 'εμφυσιόω',
    'εξ|αγω': 'ἐξάγω',
    'εξ|ακριβοω': 'εξἀκριβόω',
    'εξ|αλειφω': 'εξαλείφω',
    'εξ|αλιζω': 'εξἁλίζω',
    'εξ|αλλασσω': 'εξἀλλάσσω',
    'εξ|αμαρτανω': 'εξἁμαρτάνω',
    'εξ|αμαω': 'εξἀμάω',
    'εξ|αναλυω': 'ἐξαναλύω',
    'εξ|αντλεω': 'εξαντλώ',
    'εξ|ανω': 'εξἄνω',
    'εξ|απολλυμι': 'εξἀπόλλυμι',
    'εξ|απορεω': 'εξἀπορέω',
    'εξ|αριθμεω': 'εξἀριθμέω',
    'εξ|αρκεω': 'εξἀρκέω',
    'εξ|αρπαζω': 'ἐξαρπάζω',
    'εξ|αρτυω': 'ἐξαρτύω',
    'εξ|ασθενεω': 'ἐξασθενέω',
    'εξ|ασκεω': 'εξἀσκέω',
    'εξ|εγειρω': 'εξεγείρω',
    'εξ|ελαυνω': 'ἐξελαύνω',
    'εξ|ελισσω': 'εξελίσσομαι',
    'εξ|εμεω': 'εξἐμέω',
    'εξ|εργαζομαι': 'ἐξεργάζομαι',
    'εξ|ερευγομαι': 'εξἐρεύγομαι',
    'εξ|ερευναω': 'εξερευνάω',
    'εξ|ερεω': 'ἐξερέω',
    'εξ|ερημοω': 'εξἐρημόω',
    'εξ|εριζω': 'εξἐρίζω',
    'εξ|ερχομαι': 'ἐξέρχομαι',
    'εξ|εσθιω': 'εξἐσθίω',
    'εξ|εστω': 'ἐξέστω',
    'εξ|εχω': 'ἐξέχω',
    'εξ|ιλασκομαι': 'εξἱλάσκομαι',
    'εξ|ιστημι': 'ἐξίστημι',
    'εξ|οδευω': 'εξὁδεύω',
    'εξ|ομοιοω': 'εξὁμοιόω',
    'εξ|ομολογεω': 'ἐξομολογέω',
    'εξ|οπλιζω': 'εξοπλίζω',
    'εξ|ορμαω': 'εξὁρμάω',
    'εξ|υβριζω': 'ἐξυβρίζω',
    'εξ|υψοω': 'εξὑψόω',
    'επι|βουλευω': 'ἐπιβουλεύω',
    'επι|βρεχω': 'επιβρέχω',
    'επι|γελαω': 'επιγελάω',
    'επι|γεμιζω': 'επιγεμίζω',
    'επι|διωκω': 'επιδιώκω',
    'επι|επω': 'επἔπω',
    'επι|θεωρεω': 'επιθεωρέω',
    'επι|θυω': 'επιθύω',
    'επι|καθημαι': 'επικάθημαι',
    'επι|καιω': 'επικαίω',
    'επι|καταραομαι': 'επικαταράομαι',
    'επι|κλινω': 'ἐπίκλιντρον',
    'επι|κοινωνεω': 'επικοινωνέω',
    'επι|κοσμεω': 'επικοσμέω',
    'επι|κουφιζω': 'επικουφίζω',
    'επι|κραταιοω': 'επικραταιόω',
    'επι|κρατεω': 'ἐπικρατέω',
    'επι|κρουω': 'επικρούω',
    'επι|λαμπω': 'επιλάμπω',
    'επι|λογιζομαι': 'επιλογίζομαι',
    'επι|πεμπω': 'επιπέμπω',
    'επι|σειω': 'επισείω',
    'επι|σπευδω': 'επισπεύδω',
    'επι|σπλαγχνιζομαι': 'επισπλαγχνίζομαι',
    'επι|σπουδαζω': 'επισπουδάζω',
    'επι|στρατευομαι': 'ἐπιστρατεύω',
    'επι|συνεχω': 'επισυνέχω',
    'επι|συστρεφω': 'επισυστρέφω',
    'επι|σφραγιζω': 'επισφραγίζω',
    'επι|ταρασσω': 'επιταράσσω',
    'επι|τηρεω': 'ἐπιτηρέω',
    'επι|τρεχω': 'ἐπιτρέχω',
    'επι|φυτευω': 'επιφυτεύω',
    'επι|φυω': 'επιφύω',
    'επι|χαιρω': 'επιχαίρω',
    'επι|χωρεω': 'επιχωρέω',
    'κατα|βαρυνω': 'καταβαρύνω',
    'κατα|βλαπτω': 'καταβλάπτω',
    'κατα|βοσκω': 'καταβόσκω',
    'κατα|γηρασκω': 'καταγηράσκω',
    'κατα|γογγυζω': 'καταγογγύζω',
    'κατα|γραφω': 'καταγράφω',
    'κατα|δεσμευω': 'καταδεσμεύω',
    'κατα|ιστημι': 'καθἵστημι',
    'κατα|καμπτω': 'κατακάμπτω',
    'κατα|κενοω': 'κατακενόω',
    'κατα|κληρονομεω': 'κατακληρονομέω',
    'κατα|κληροω': 'κατακληρόω',
    'κατα|κρατεω': 'κατακρατέω',
    'κατα|κρυπτω': 'κατακρύπτω',
    'κατα|λιθοβολεω': 'καταλιθοβολέω',
    'κατα|μαρτυρομαι': 'καταμαρτύρομαι',
    'κατα|μετρεω': 'καταμετρέω',
    'κατα|παιω': 'καταπαίω',
    'κατα|πετομαι': 'καταπέτομαι',
    'κατα|πιστευω': 'καταπιστεύω',
    'κατα|πλασσω': 'κατάπλασμα',
    'κατα|πολεμεω': 'καταπολεμέω',
    'κατα|προδιδωμι': 'καταπροδίδωμι',
    'κατα|ριπτω': 'καταῥίπτω',
    'κατα|σπαταλαω': 'κατασπαταλώ',
    'κατα|σπαω': 'κατασπάω',
    'κατα|σπευδω': 'κατασπεύδω',
    'κατα|στεγω': 'κατάστεγος',
    'κατα|στεναζω': 'καταστενάζω',
    'κατα|σφαζω': 'κατασφάζω',
    'κατα|τασσω': 'κατατάσσω',
    'κατα|τριζω': 'κατατρίζω',
    'κατα|τρωγω': 'κατατρώγω',
    'κατα|φρασσω': 'καταφράσσω',
    'κατα|φυτευω': 'καταφυτεύω',
    'κατα|φυω': 'καταφύω',
    'κατα|χριω': 'καταχρίω',
    'κατα|χωριζω': 'καταχωρίζω',
    'μετα|διωκω': 'μεταδιώκω',
    'μετα|ιστημι': 'μεθἵστημι',
    'μετα|κομιζω': 'μετακομίζω',
    'μετα|παιδευω': 'μεταπαιδεύω',
    'μετα|πειθω': 'μεταπείθω',
    'μετα|πιπτω': 'μεταπίπτω',
    'μετα|φερω': 'μεταφέρω',
    'παρα|βασιλευω': 'παραβασιλεύω',
    'παρα|βλεπω': 'παραβλέπω',
    'παρα|δοξαζω': 'παραδοξάζω',
    'παρα|θλιβω': 'παραθλίβω',
    'παρα|καθευδω': 'παρακαθεύδω',
    'παρα|κομιζω': 'παρακομίζω',
    'παρα|λειπω': 'παραλείπω',
    'παρα|πεμπω': 'παραπέμπω',
    'παρα|ριπτω': 'παραῥίπτω',
    'παρα|σιωπαω': 'παρασιωπάω',
    'παρα|τασσω': 'παρατάσσω',
    'παρα|τρεχω': 'παρατρέχω',
    'παρα|χωρεω': 'παραχωρέω',
    'περι|αιρω': 'περιαἴρω',
    'περι|δειπνεω': 'περίδειπνον',
    'περι|ειμι': 'περίειμι',
    'περι|καθαιρω': 'περικαθαίρω',
    'περι|καθαριζω': 'περικαθαρίζω',
    'περι|καθημαι': 'περικάθημαι',
    'περι|καιω': 'περικαίω',
    'περι|κλαω': 'περικλάω',
    'περι|κρατεω': 'περικρατέω',
    'περι|λαμβανω': 'περιλαμβάνω',
    'περι|λυω': 'περιλύω',
    'περι|οδευω': 'περιοδεύων',
    'περι|οικοδομεω': 'περιοἰκοδομέω',
    'περι|πλασσω': 'περιπλάσσω',
    'περι|πλεκω': 'περιπλέκω',
    'περι|πορευομαι': 'περιπορεύομαι',
    'περι|στελλω': 'περιστέλλω',
    'περι|συρω': 'περισύρω',
    'περι|σχιζω': 'περισχίζω',
    'περι|φυτευω': 'περιφυτεύω',
    'περι|ψυχω': 'περιψύχω',
    'προ|αγωνιζομαι': 'προἀγωνίζομαι',
    'προ|αιρω': 'προαἴρω',
    'προ|ανατελλω': 'προἀνατέλλω',
    'προ|βασανιζω': 'προβασανίζω',
    'προ|ειμι': 'πρόειμι',
    'προ|εμεω': 'προἐμέω',
    'προ|ηκω': 'προἥκω',
    'προ|καθημαι': 'προκάθημαι',
    'προ|καταλαμβανω': 'προκαταλαμβάνω',
    'προ|καταλυω': 'προκαταλύω',
    'προ|κρινω': 'προκρίνω',
    'προ|μηνυω': 'προμηνύω',
    'προ|πιπτω': 'προπίπτω',
    'προ|πρασσω': 'προπράσσω',
    'προ|τιθημι': 'προτίθημι',
    'προ|τιμαω': 'προτιμάω',
    'προ|φασκω': 'προφάσκω',
    'προ|φυλασσω': 'προφυλάσσω',
    'προσ|αναπαυω': 'προσἀναπαύω',
    'προσ|ανατρεπω': 'προσἀνατρέπω',
    'προσ|αναφερω': 'προσἀναφέρω',
    'προσ|αξιοω': 'προσἀξιόω',
    'προσ|απολυω': 'προσἀπολύω',
    'προσ|αυξανω': 'προσαὐξάνω',
    'προσ|βαλλω': 'προσβάλλω',
    'προσ|γελαω': 'προσγελάω',
    'προσ|διδωμι': 'προσδίδωμι',
    'προσ|δοκεω': 'προσδοκέω',
    'προσ|εκλυω': 'προσἐκλύω',
    'προσ|ηκω': 'προσήκω',
    'προσ|καμνω': 'προσκάμνω',
    'προσ|κειμαι': 'πρόσκειμαι',
    'προσ|κρουω': 'προσκρούω',
    'προσ|λογιζομαι': 'προσλογίζομαι',
    'προσ|μαρτυρομαι': 'προσμαρτύρομαι',
    'προσ|ονομαζω': 'προσὀνομάζω',
    'προσ|παιζω': 'προσπαίζω',
    'προσ|παρακαλεω': 'προσπαρακαλέω',
    'προσ|πασχω': 'προσπάσχω',
    'προσ|πετομαι': 'προσπέτομαι',
    'προσ|πυροω': 'προσπυρόω',
    'προσ|χαιρω': 'προσχαίρω',
    'προσ|χωρεω': 'προσχωρέω',
    'συ|λυω': 'συλλύω',
    'συ|σειω': 'συσσείω',
    'συμ|βασταζω': 'συμβαστάζω',
    'συμ|μαχομαι': 'συμμάχομαι',
    'συμ|μεταγω': 'συμμετάγω',
    'συμ|μισεω': 'συμμισέω',
    'συμ|μολυνω': 'συμμολύνω',
    'συμ|παιω': 'συμπαίω',
    'συμ|περιεχω': 'συμπεριέχω',
    'συμ|περιφερω': 'συμπεριφέρω',
    'συμ|πιπτω': 'συμπίπτω',
    'συμ|πλεκω': 'συμπλέκω',
    'συμ|πραγματευομαι': 'συμπραγματεύομαι',
    'συμ|προπεμπω': 'συμπροπέμπω',
    'συμ|φρονεω': 'συμφρονέω',
    'συν|αδω': 'συνᾄδω',
    'συν|αινεω': 'συναἰνέω',
    'συν|αναφερω': 'συνἀναφέρω',
    'συν|ανοιγω': 'συνἀνοίγω',
    'συν|απολυω': 'συνἀπολύω',
    'συν|αριθμεω': 'συνἀριθμέω',
    'συν|αυλιζομαι': 'συναὐλίζομαι',
    'συν|βαλλω': 'συμβάλλω',
    'συν|βουλευω': 'συμβουλεύω',
    'συν|βραβευω': 'συμβραβεύω',
    'συν|δειπνεω': 'συνδειπνέω',
    'συν|εγγιζω': 'συνἐγγίζω',
    'συν|εθιζω': 'συνἐθίζω',
    'συν|εισειμι': 'συνεἴσειμι',
    'συν|εκπορευομαι': 'συνἐκπορεύομαι',
    'συν|εξειμι': 'συνἔξειμι',
    'συν|επισκεπτομαι': 'συνἐπισκέπτομαι',
    'συν|επισταμαι': 'συνἐπίσταμαι',
    'συν|επισχυω': 'συνἐπισχύω',
    'συν|εστω': 'συνἔστω',
    'συν|ηγεομαι': 'συνἡγέομαι',
    'συν|ηκω': 'συνἥκω',
    'συν|ιστημι': 'συνίστημι',
    'συν|κλαω': 'συγκλάω',
    'συν|κοπτω': 'συγκόπτω',
    'συν|κρυπτω': 'συγκρύπτω',
    'συν|κτιζω': 'συγκτίζω',
    'συν|λοιδορεω': 'συλλοιδορέω',
    'συν|λυω': 'συλλύω',
    'συν|μαχομαι': 'συμμάχομαι',
    'συν|μισεω': 'συμμισέω',
    'συν|οιομαι': 'συνοἴομαι',
    'συν|ομολογεω': 'συνὁμολογέω',
    'συν|πιπτω': 'συμπίπτω',
    'συν|πλασσω': 'συμπλάσσω',
    'συν|πλεκω': 'συμπλέκω',
    'συν|πολεμεω': 'συμπολεμέω',
    'συν|πορευομαι': 'συμπορεύομαι',
    'συν|πωλεω': 'συμπωλέω',
    'συν|σπαω': 'συσπάω',
    'συν|στρεφω': 'συστρέφω',
    'συν|ταρασσω': 'συνταρακτικός',
    'συν|τιθημι': 'συντίθημι',
    'συν|φλογιζω': 'συμφλογίζω',
    'συν|φωνεω': 'συμφωνέω',
    'υπερ|αγω': 'υπερἄγω',
    'υπερ|ειμι': 'υπερεἰμί',
    'υπερ|ισχυω': 'υπερισχύω',
    'υπερ|κειμαι': 'υπερκεῖμαι',
    'υπερ|οραω': 'ὑπεροράω',
    'υπερ|ριπτω': 'υπερῥίπτω',
    'υπερ|τηκω': 'υπερτήκω',
    'υπερ|τιθημι': 'υπερτίθημι',
    'υπερ|τιμαω': 'υπερτιμάω',
    'υπερ|φερω': 'ὑπερφέρω',
    'υπερ|φωνεω': 'υπερφωνέω',
    'υπο|βλεπω': 'υποβλέπω',
    'υπο|γραφω': 'υπογράφω',
    'υπο|ιστημι': 'υπἵστημι',
    'υπο|καιω': 'υποκαίω',
    'υπο|κειμαι': 'ὑπόκειμαι',
    'υπο|λυω': 'υπολύω',
    'υπο|νυσσω': 'υπονύσσω',
    'υπο|πιπτω': 'υποπίπτω',
    'υπο|στηριζω': 'υποστηρίζω',
    'υπο|φαινω': 'υποφαίνω',
  };

  /// Display lemma of the compound `preverb + baseNormalizedLemma`
  /// (e.g. συμπίπτω for base πίπτω with preverb συν-), if such a verb
  /// lemma exists in the Strong index, else null. Used only to show
  /// the full infinitive under a derived form; the derived code (and
  /// therefore the displayed meaning) is unchanged.
  List<String> _compoundCandidates(String baseNormalizedLemma, String preverb) {
    final stem = _fold(_lemmaStem(baseNormalizedLemma));
    final bare = 'αεηιουω'.contains(preverb[preverb.length - 1])
        ? preverb.substring(0, preverb.length - 1)
        : preverb;
    final variants = <String>{
      '$preverb$stem',
      '$bare$stem',
      if (preverb == 'συν') 'συμπ$stem',
      if (preverb == 'συν') 'συλ$stem',
      if (preverb == 'συν') 'συρ$stem',
      if (preverb == 'συν') 'συσ$stem',
      if (preverb == 'συν') 'συγ$stem',
      if (preverb == 'συμ') 'συμπ$stem',
      if (preverb == 'συ') 'συλ$stem',
      if (preverb == 'συ') 'συρ$stem',
      if (preverb == 'συ') 'συσ$stem',
      if (preverb == 'συ') 'συγ$stem',
    };
    return variants.toList();
  }

  String? compoundLemma(String baseNormalizedLemma, String preverb) {
    final inserted = _insertedCompounds['$preverb|$baseNormalizedLemma'];
    if (inserted != null) return inserted;
    for (final candidate in _compoundCandidates(baseNormalizedLemma, preverb)) {
      final lemma = _lemmaByStem[candidate];
      if (lemma != null) return lemma;
    }
    return null;
  }

  /// Code of the compound lemma, if any (see [compoundLemma]).
  String? compoundCode(String baseNormalizedLemma, String preverb) {
    final inserted = _insertedCompounds['$preverb|$baseNormalizedLemma'];
    if (inserted != null) {
      return _byLemmaStem[_fold(_lemmaStem(normalize(inserted)))];
    }
    for (final candidate in _compoundCandidates(baseNormalizedLemma, preverb)) {
      final code = _byLemmaStem[candidate];
      if (code != null) return code;
    }
    return null;
  }

  final Map<String, List<(String, String)>> _verbsByPrefix = {};
  final Map<String, List<(String, String)>> _nounsByPrefix = {};
  bool _indexed = false;

  void _indexPools() {
    if (_indexed) return;
    _indexed = true;
    for (final entry in _verbs) {
      final stem = entry.$1;
      _verbsByPrefix
          .putIfAbsent(
            stem.substring(0, stem.length < 2 ? stem.length : 2),
            () => [],
          )
          .add(entry);
      if (stem.length >= 4) {
        _verbsByPrefix.putIfAbsent(stem.substring(0, 4), () => []).add(entry);
      }
    }
    for (final entry in _nouns) {
      final stem = entry.$1;
      _nounsByPrefix
          .putIfAbsent(
            stem.substring(0, stem.length < 2 ? stem.length : 2),
            () => [],
          )
          .add(entry);
      if (stem.length >= 4) {
        _nounsByPrefix.putIfAbsent(stem.substring(0, 4), () => []).add(entry);
      }
    }
  }

  List<(String, String)> _candidates(
    List<(String, String)> variants,
    Map<String, List<(String, String)>> index,
    List<(String, String)> pool,
  ) {
    final seen = <(String, String)>{};
    final out = <(String, String)>[];
    for (final (stem, _) in variants) {
      for (final key in [
        if (stem.length >= 2) stem.substring(0, 2),
        if (stem.length >= 4) stem.substring(0, 4),
      ]) {
        for (final entry in index[key] ?? const []) {
          if (seen.add(entry)) out.add(entry);
        }
      }
    }
    return out.isEmpty ? pool : out;
  }

  final Map<String, String> _cache = {};

  /// Strong code (e.g. `G2578`) derived from [form] and its morphology
  /// [tag], or '' when no confident match exists.
  String strongFor(String form, String tag) {
    final key = '$form\u0000$tag';
    return _cache[key] ??= _derive(form, tag);
  }

  String _derive(String form, String tag) {
    final trimmed = tag.trim();
    if (trimmed.startsWith('RA')) return 'G3588'; // article ὁ
    if (trimmed.contains('PRI')) return ''; // proper noun: no derivation
    final fn = normalize(form).replaceAll(RegExp(r'[.,’·]+$'), '');
    if (fn.isEmpty) return '';
    if (trimmed.startsWith('V')) {
      var tense = '';
      var mood = '';
      final dash = trimmed.indexOf('-');
      if (dash >= 0) {
        var rest = trimmed.substring(dash + 1);
        if (rest.isNotEmpty && int.tryParse(rest[0]) != null) {
          rest = rest.substring(1);
        }
        if (rest.isNotEmpty) tense = rest[0];
        if (rest.length > 2) mood = rest[2];
      }
      return _best(_verbVariants(fn, tense, mood), _verbs, true) ?? '';
    }
    if (trimmed.startsWith('ADV') ||
        trimmed.startsWith('PREP') ||
        trimmed.startsWith('CONJ')) {
      return '';
    }
    if (trimmed.startsWith('N') || trimmed.startsWith('A')) {
      // Capitalized noun forms are overwhelmingly proper names in the
      // untagged corpora; deriving a common-noun lemma for them would
      // show a wrong meaning, so leave them without derivation.
      if (form.isNotEmpty && RegExp(r'^\p{Lu}', unicode: true).hasMatch(form)) {
        return '';
      }
      return _best([(stripSuffix(fn, _nounSuffixes), '')], _nouns, false) ?? '';
    }
    return '';
  }

  String? _best(
    List<(String, String)> variants,
    List<(String, String)> pool,
    bool isVerb,
  ) {
    _indexPools();
    final candidates = _candidates(
      variants,
      isVerb ? _verbsByPrefix : _nounsByPrefix,
      pool,
    );
    var bestScore = -1;
    final best = <String>{};
    for (final (stem, preverb) in variants) {
      if (stem.length < 2) continue;
      for (final (lemmaStem, code) in candidates) {
        final score = _relationScore(stem, lemmaStem, preverb, isVerb);
        if (score == null) continue;
        if (score > bestScore) {
          bestScore = score;
          best
            ..clear()
            ..add(code);
        } else if (score == bestScore) {
          best.add(code);
        }
      }
    }
    return best.length == 1 ? best.first : null;
  }

  static int? _relationScore(
    String stem,
    String lemmaStem,
    String preverb,
    bool isVerb,
  ) {
    if (stem.length < 2 || lemmaStem.length < 2) return null;
    if (stem == lemmaStem) return 100 + lemmaStem.length;
    if (stem.length < 3 || lemmaStem.length < 3) return null;
    if (lemmaStem.startsWith(stem) &&
        lemmaStem.length - stem.length == 1 &&
        (preverb.isNotEmpty || lemmaStem.length >= 5)) {
      return 80 + lemmaStem.length;
    }
    if (stem.startsWith(lemmaStem) &&
        stem.length - lemmaStem.length == 1 &&
        (preverb.isNotEmpty || lemmaStem.length >= 5)) {
      return 80 + lemmaStem.length;
    }
    if (isVerb && preverb.isNotEmpty && lemmaStem.startsWith(preverb)) {
      final rest = lemmaStem.substring(preverb.length);
      if (stem.length >= 4 &&
          (rest == stem ||
              (rest.length == stem.length + 1 && rest.startsWith(stem)) ||
              (stem.length == rest.length + 1 && stem.startsWith(rest)))) {
        return 90 + lemmaStem.length;
      }
    }
    if (isVerb && stem.length >= 5) {
      if (lemmaStem.endsWith(stem)) return 70 + lemmaStem.length;
      if (lemmaStem.endsWith(stem.substring(0, stem.length - 1))) {
        return 60 + lemmaStem.length;
      }
    }
    var common = 0;
    while (common < stem.length &&
        common < lemmaStem.length &&
        stem[common] == lemmaStem[common]) {
      common++;
    }
    if (common >= 5 &&
        stem.length - common <= 1 &&
        lemmaStem.length - common <= 1) {
      return 75 + common;
    }
    return null;
  }

  List<(String, String)> _verbVariants(String fn, String tense, String mood) {
    final bases = <(String, String)>[(fn, '')];
    for (final preverb in _preverbs) {
      var stripped = false;
      for (final candidate in [
        preverb,
        if ('αεηιουω'.contains(preverb[preverb.length - 1]))
          preverb.substring(0, preverb.length - 1),
      ]) {
        if (fn.startsWith(candidate) && fn.length - candidate.length >= 4) {
          bases.add((fn.substring(candidate.length), preverb));
          stripped = true;
          break;
        }
      }
      if (stripped) break;
    }
    final suffixes = switch (mood) {
      'N' => _suffixesInfinitive,
      'P' => _suffixesParticiple,
      'D' => _suffixesImperative,
      _ => _suffixesIndicative,
    };
    final out = <(String, String)>[];
    final seen = <(String, String)>{};
    void emit(String stem, String preverb) {
      if (seen.add((stem, preverb))) out.add((stem, preverb));
    }

    for (final (base, preverb) in bases) {
      for (final variant in _augmentVariants(base, tense, mood)) {
        final stem = stripSuffix(variant, suffixes);
        emit(_fold(stem), preverb);
        // -κεν aorists of athematic verbs (ἔθηκεν, ἔδωκεν): the stem
        // before the ending keeps the -κ-; also try without it.
        if ((tense == 'A' || tense == '2') && variant.endsWith('κεν')) {
          final short = variant.substring(0, variant.length - 3);
          emit(_fold(stripSuffix(short, suffixes)), preverb);
        }
        // Second-aorist stems often drop the present stem's final
        // consonant (ἔπεσεν -> πεσ- beside πίπτω; alternates above
        // cover suppletive stems such as σχ- for ἔχω).
        if (stem.length >= 3) {
          emit(_fold(stem.substring(0, stem.length - 1)), preverb);
        }
        emit(_fold(_undouble(stem)), preverb);
        emit(_fold(stripTrailingVowel(stem)), preverb);
        // Reduplicated perfect stems (γεγον-, γεγενημεν-): emit the
        // stem without the reduplication syllable.
        if (stem.length >= 4 && stem[0] == stem[2]) {
          emit(_fold(stem.substring(2)), preverb);
        }
        // Past-tense stems that lost their initial vowel with the
        // augment (ἦλθεν -> λθ-): also try with ε restored (ελθ-).
        if ((tense == 'A' || tense == '2' || tense == 'I') &&
            stem.isNotEmpty &&
            !_vowels.contains(stem[0])) {
          emit(_fold('ε$stem'), preverb);
        }
        if (mood == 'P' || mood == 'N') {
          if (stem.length >= 5) {
            emit(_fold(stem.substring(0, stem.length - 2)), preverb);
          }
        }
      }
    }
    return out;
  }

  static String _undouble(String s) {
    final out = StringBuffer();
    String? previous;
    for (var i = 0; i < s.length; i++) {
      final ch = s[i];
      if (ch != previous) out.write(ch);
      previous = ch;
    }
    return out.toString();
  }

  static String stripTrailingVowel(String s) {
    if (s.length >= 3 && 'αεηιουω'.contains(s[s.length - 1])) {
      return s.substring(0, s.length - 1);
    }
    return s;
  }

  List<String> _augmentVariants(String s, String tense, String mood) {
    if (mood != 'I' || !const {'A', 'I', 'L', '2'}.contains(tense)) {
      return [s];
    }
    final out = [s];
    for (final augment in _augments) {
      if (s.startsWith(augment) && s.length - augment.length >= 3) {
        out.add(s.substring(augment.length));
        break;
      }
    }
    for (final (initial, restored) in _augmentRestores) {
      if (s.startsWith(initial) &&
          s.length - initial.length + restored.length >= 3) {
        out.add('$restored${s.substring(initial.length)}');
      }
    }
    return out;
  }

  static List<String> _longestFirst(List<String> suffixes) =>
      [...suffixes]..sort((a, b) => b.length.compareTo(a.length));

  static String stripSuffix(String s, List<String> suffixes) {
    for (final suffix in _longestFirst(suffixes)) {
      if (s.endsWith(suffix) && s.length - suffix.length >= 2) {
        return s.substring(0, s.length - suffix.length);
      }
    }
    return s;
  }

  static String _fold(String s) =>
      s.replaceAll('ψ', 'π').replaceAll('ξ', 'κ').replaceAll('σσ', 'σ');

  static bool _verbLike(String normalized) =>
      normalized.endsWith('ω') ||
      normalized.endsWith('ομαι') ||
      normalized.endsWith('μαι') ||
      normalized.endsWith('μι');

  static String _lemmaStem(String normalized) {
    for (final suffix in const ['ομαι', 'μαι', 'μι', 'ω']) {
      if (normalized.endsWith(suffix) &&
          normalized.length - suffix.length >= 2) {
        return normalized.substring(0, normalized.length - suffix.length);
      }
    }
    return normalized;
  }

  /// Lemma stem -> irregular aorist/perfect stem (folded, normalized).
  static const _alternateStems = <String, List<String>>{
    'πιπτ': ['πεσ'],
    'εχ': ['σχ'],
    'σχ': ['εχ'],
    'βαιν': ['βη', 'βα'],
    'ερχ': ['ελθ'],
    'γιν': ['γεν', 'γεγον'],
    'γιγν': ['γεν', 'γεγον'],
    'εσθι': ['φαγ'],
    'λαμβαν': ['λαβ', 'λημφ'],
    'τιθη': ['θη'],
    'διδω': ['δω'],
    'ιστη': ['στη'],
    'φερ': ['ενεγ'],
    'αναβαιν': ['αναβη'],
    'εισερχ': ['εισελθ'],
    'εξερχ': ['εξελθ'],
    'προσερχ': ['προσελθ'],
    'ανερχ': ['ανελθ'],
  };

  static String _nounLemmaStem(String normalized) {
    for (final suffix in _longestFirst(_nomEndings)) {
      if (normalized.endsWith(suffix) &&
          normalized.length - suffix.length >= 3) {
        return normalized.substring(0, normalized.length - suffix.length);
      }
    }
    return normalized;
  }

  static const _vowels = 'αεηιουω';

  static const _preverbs = [
    'κατα',
    'παρα',
    'αντι',
    'απο',
    'προσ',
    'περι',
    'υπερ',
    'μετα',
    'ανα',
    'συμ',
    'συν',
    'προ',
    'υπο',
    'δια',
    'επι',
    'αμφι',
    'ομο',
    'συ',
    'εκ',
    'εξ',
    'εις',
    'εν',
  ];
  static const _augments = [
    'ου',
    'ει',
    'οι',
    'αυ',
    'ευ',
    'ε',
    'η',
    'ω',
    'α',
    'ο',
  ];
  static const _augmentRestores = [
    ('η', 'α'),
    ('ω', 'ο'),
    ('ου', 'ο'),
    ('ει', 'ε'),
  ];
  static const _suffixesIndicative = [
    'θησομεθα',
    'θησεσθε',
    'θησονται',
    'θησομαι',
    'θησεται',
    'θησει',
    'θησε',
    'θησ',
    'θημεθα',
    'θησαν',
    'θητε',
    'θημαι',
    'θην',
    'θη',
    'σαμεν',
    'σατε',
    'σαν',
    'σαι',
    'σα',
    'αμεν',
    'ατε',
    'αν',
    'ομεθα',
    'εσθε',
    'ονται',
    'ομαι',
    'εται',
    'εσαι',
    'ειται',
    'ουμαι',
    'ουσιν',
    'ουσι',
    'ομεν',
    'ετε',
    'εις',
    'ει',
    'ω',
    'ο',
    'ε',
    'μεθα',
    'νται',
    'μαι',
    'ται',
    'μι',
    'ησαν',
    'ητε',
    'ημεν',
    'ης',
    'η',
    'ον',
    'ες',
    'ας',
    'α',
    'ν',
  ];
  static const _suffixesInfinitive = [
    'εσθαι',
    'ασθαι',
    'ισθαι',
    'σθαι',
    'ηναι',
    'ειναι',
    'θηναι',
    'θειν',
    'ειν',
    'σαι',
    'ναι',
    'αι',
  ];
  static const _suffixesParticiple = [
    'υιασ',
    'υιου',
    'υιαι',
    'υια',
    'οτα',
    'οτεσ',
    'οτων',
    'οτοσ',
    'οντα',
    'ουσα',
    'ομενησ',
    'ομενοσ',
    'ομενοι',
    'ομενων',
    'ομενους',
    'ομεναι',
    'ομενασ',
    'ομενου',
    'ομενη',
    'ομενο',
    'θεισα',
    'θεισαν',
    'θεισησ',
    'θεισαι',
    'θεντεσ',
    'θεντων',
    'θεντα',
    'θεντοσ',
    'θεισ',
    'σαντεσ',
    'σαντων',
    'σαντα',
    'σαντοσ',
    'σασα',
    'σασαν',
    'σασησ',
    'ουσα',
    'ουσαν',
    'ουσαι',
    'ουσασ',
    'ουσησ',
    'ουσιν',
    'ουσι',
    'οντεσ',
    'οντων',
    'οντα',
    'οντασ',
    'οντοσ',
    'ον',
    'ων',
  ];
  static const _suffixesImperative = [
    'εσθω',
    'εσθε',
    'ατω',
    'ατε',
    'αθι',
    'ου',
    'ε',
    'ον',
  ];
  static const _nounSuffixes = [
    'εων',
    'οων',
    'ων',
    'ουσ',
    'ουν',
    'εα',
    'εασ',
    'οσ',
    'ου',
    'ω',
    'οις',
    'οι',
    'ον',
    'ο',
    'ασ',
    'α',
    'εσ',
    'ησ',
    'ην',
    'η',
    'υσ',
    'υ',
    'ωσ',
    'ισ',
    'ιν',
    'ι',
  ];
  static const _nomEndings = [
    'ουσ',
    'εωσ',
    'ωσ',
    'οσ',
    'ασ',
    'ησ',
    'εσ',
    'α',
    'η',
    'ο',
    'ν',
    'ισ',
    'υσ',
    'υ',
    'ω',
  ];
}
