import 'package:material_ui/material_ui.dart';

import 'screens/language_picker_screen.dart';

void main() {
  runApp(const MusicLangApp());
}

class MusicLangApp extends StatelessWidget {
  const MusicLangApp({super.key});

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF0E0E14);
    return MaterialApp(
      title: 'Music Lang',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: background,
        appBarTheme: const AppBarTheme(backgroundColor: background),
      ),
      home: const LanguagePickerScreen(),
    );
  }
}

/*


❯ def get_lyrics(title, artist):
    """Get lyrics from Genius API with verification and proxy support for production"""
    # Get Genius API token
    genius_token = settings.GENIUS_ACCESS_TOKEN
    
    if not genius_token:
        print("Genius API token not found. Set GENIUS_ACCESS_TOKEN in settings.")
        return None
    
    # Set up Genius API client
    genius = lyricsgenius.Genius(genius_token)
    genius.verbose = False  # Turn off status messages
    genius.timeout = 30
    genius.sleep_time = 1.0  # Add delay to avoid rate limits
    
    # Configure proxy if provided (for production environments)
    proxy_url = os.environ.get('PROXY_URL')
    if proxy_url:
        print(f"Using proxy for Genius API requests")
        genius._session.proxies = {
            'http': proxy_url,
            'https': proxy_url
        }
    
    def normalize_for_comparison(s):
        """Normalize string for fuzzy matching"""
        return re.sub(r'[^\w\s]', '', s.lower()).strip()
    
    def strip_remaster_suffixes(title):
        """Remove common remaster/version suffixes that break Genius search"""
        # Remove patterns like: - Remaster, (Remaster), - Remastered, (2009 Remaster), etc.
        patterns = [
            r'\s*-\s*Remaster(ed)?(\s+\d+)?$',
            r'\s*\(\s*Remaster(ed)?(\s+\d+)?\s*\)$',
            r'\s*-\s*\d+\s*Remaster(ed)?$',
            r'\s*\(\s*\d+\s*Remaster(ed)?\s*\)$',
            r'\s*-\s*Remastered\s+Version$',
            r'\s*\(\s*Remastered\s+Version\s*\)$',
        ]
        
        cleaned = title
        for pattern in patterns:
            cleaned = re.sub(pattern, '', cleaned, flags=re.IGNORECASE).strip()
        
        return cleaned
    
    def titles_match(title1, title2, threshold=0.7):
        """Check if two titles are similar enough"""
        norm1 = normalize_for_comparison(title1)
        norm2 = normalize_for_comparison(title2)
        
        # Exact match
        if norm1 == norm2:
            return True
        
        # Check if one contains the other (for feat. versions)
        if norm1 in norm2 or norm2 in norm1:
            return True
        
        # Fuzzy similarity
        similarity = SequenceMatcher(None, norm1, norm2).ratio()
        return similarity >= threshold
    
    try:
        print(f"Searching Genius for: '{title}' by '{artist}'")
        
        # First attempt: Try original title
        song = genius.search_song(title, artist)
        
        # If not found, try without remaster suffixes
        if not song:
            cleaned_title = strip_remaster_suffixes(title)
            if cleaned_title != title:
                print(f"  Retrying without remaster suffix: '{cleaned_title}'")
                song = genius.search_song(cleaned_title, artist)
        
        # If still not found, try simplified title (remove feat., parentheses, etc.)
        if not song:
            simplified_title = re.sub(r'\(.*?\)', '', title).strip()
            simplified_title = re.sub(r'\[.*?\]', '', simplified_title).strip()
            simplified_title = re.sub(r'feat\..*', '', simplified_title, flags=re.IGNORECASE).strip()
            
            if simplified_title != title:
                print(f"  Retrying with simplified title: '{simplified_title}'")
                song = genius.search_song(simplified_title, artist)
        
        if song:
            print(f"Genius returned: '{song.title}' by '{song.artist}'")
            
            # Verify the returned song matches what we requested
            if not titles_match(song.title, title):
                print(f"⚠️ WARNING: Genius returned wrong song!")
                print(f"  Requested: '{title}'")
                print(f"  Got: '{song.title}'")
                print(f"✗ Still wrong song, using anyway (may have sync issues)")
            else:
                print(f"✓ Correct song found!")
            
            # Preprocess lyrics to remove Genius explanations and annotations
            return preprocess_genius_lyrics(song.lyrics)
        
        print("✗ No lyrics found on Genius")
        return None
    except Exception as e:
        print(f"Error fetching lyrics: {e}")
        traceback.print_exc()
        return None


def get_lyrics_from_musixmatch(spotify_track_id, title, artist):
    """
    Get lyrics from Musixmatch API using Spotify track ID
    
    API Endpoint: GET /ws/1.1/track.lyrics.get
    Parameters:
        - track_spotify_id: Spotify track ID
        - apikey: Your Musixmatch API key
    
    Returns: Clean lyrics text or None
    """
    musixmatch_api_key = os.environ.get("MUSIXMATCH_API_KEY")
    
    if not musixmatch_api_key:
        print("Musixmatch API key not found")
        return None
    
    try:
        print(f"Fetching lyrics from Musixmatch for: '{title}' by '{artist}'")
        
        # Call Musixmatch API with Spotify ID
        url = "https://api.musixmatch.com/ws/1.1/track.lyrics.get"
        params = {
            "track_spotify_id": spotify_track_id,
            "apikey": musixmatch_api_key
        }
        
        response = requests.get(url, params=params, timeout=30)
        response.raise_for_status()
        data = response.json()
        
        # Check response status
        status_code = data["message"]["header"]["status_code"]
        
        if status_code == 200:
            lyrics_body = data["message"]["body"]["lyrics"]["lyrics_body"]
            
            # Remove Musixmatch footer (e.g., "...This Lyrics is NOT for Commercial use")
            lyrics_body = re.sub(r'\n?\*+.*?This Lyrics.*?\*+.*$', '', lyrics_body, flags=re.IGNORECASE | re.DOTALL)
            
            print(f"✓ Musixmatch returned lyrics ({len(lyrics_body)} characters)")
            
            # DEBUG: Show EVERYTHING Musixmatch returned
            lines = lyrics_body.split('\n')
            
            output_lines = [
                f"\n{'='*80}",
                f"MUSIXMATCH COMPLETE LYRICS - Total lines: {len(lines)}",
                f"{'='*80}"
            ]
            for i, line in enumerate(lines, 1):
                output_lines.append(f"Line {i:3d}: {line}")
            output_lines.append(f"{'='*80}\n")
            
            output_str = '\n'.join(output_lines)
            print(output_str)
            
            if os.environ.get("DEBUG") == "True":
                try:
                    with open("debug.log", "a", encoding="utf-8") as f:
                        f.write(output_str)
                except Exception as e:
                    print(f"Failed to write to debug file: {e}")
            
            return lyrics_body
        elif status_code == 404:
            print(f"✗ Musixmatch: Lyrics not found for this track")
            return None
        elif status_code == 401:
            print(f"✗ Musixmatch: Authentication failed - check your API key")
            return None
        else:
            print(f"✗ Musixmatch returned status: {status_code}")
            return None
            
    except KeyError as e:

*/