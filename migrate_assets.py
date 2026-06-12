import requests
import os
import subprocess

# Configuration
BUCKET_NAME = "aimlsystems-app-db.appspot.com"
DOWNLOAD_DIR = "conference_assets"

# Asset Mapping (Filename -> Original URL)
assets = {
    # Keynote Speakers
    "speakers/rajeev.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/04/Rajeev-Rastogi.jpg",
    "speakers/michele.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/05/MicheleMagnoPhoto.jpg",
    
    # Committee Members
    "committee/giacomo.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/01/gc.jpg",
    "committee/rekha.jpg": "https://www.aimlsystems.org/2025/wp-content/uploads/2025/01/Rekha_Singhal-e1738058544759.jpg",
    "committee/debdoot.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/03/debdoot.jpeg",
    "committee/bianchi.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/01/tpc-bianchi.jpg",
    "committee/fazel.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/01/tpc-Fazel.jpg",
    "committee/kalika.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/03/images.webp",
    "committee/kishore.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/04/kishore_narang.jpeg",
    "committee/ashwin.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/04/ashwin_rao.jpg",
    "committee/marco.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/01/itc-marco-1.jpg",
    "committee/luca.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/01/wc-luca.jpg",
    "committee/subbareddy.jpg": "https://www.aimlsystems.org/2025/wp-content/uploads/2025/07/SR-Oota.jpg",
    "committee/andrea.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/03/AndreaCeni.jpg",
    "committee/francesco.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/01/fc-Francesco-1.jpg",
    "committee/chandrika.jpg": "https://www.aimlsystems.org/2023/wp-content/uploads/2023/05/chandrika_sridhar.png",
    "committee/raj.jpg": "https://www.aimlsystems.org/2023/wp-content/uploads/2023/05/raj_sharma.png",
    "committee/ojaswa.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2025/02/Adobe-Express-file-2.jpg",
    "committee/joanpaul.jpg": "https://www.aimlsystems.org/2024/wp-content/uploads/2024/02/IMG_3976-rotated-e1707495704649.jpg",
    "committee/shivani.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2023/09/Shivani_image-e1693754889802.jpg",
    "committee/massimo.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/01/web-massimo.jpg",
    "committee/pradeep.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/03/Pradeep.jpg",
    "committee/magesh.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/03/magesh.jpeg",
    "committee/dulanga.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/04/weerakoon.jpeg",
    "committee/carlos.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/03/Carlos.jpeg",
    "committee/alessandro.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/01/sc-Alessandro-1.jpg",
    "committee/shantanu.jpg": "https://www.aimlsystems.org/2024/wp-content/uploads/2023/05/Shantanu-Pal.png",
    "committee/kaushik.jpg": "https://www.aimlsystems.org/2025/wp-content/uploads/2024/05/Kaushik.jpg",
    "committee/rajeevshorey.jpg": "https://www.aimlsystems.org/2023/wp-content/uploads/2023/05/rajeev_shorey.png",
    "committee/giridhar.jpg": "https://www.aimlsystems.org/2023/wp-content/uploads/2023/05/giridhar_mandyam.png",
    "committee/michelecraighero.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/03/micheleCraighero.jpg",
    "committee/carlotta.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/03/carlotta.jpeg",
    "committee/flavia.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2026/03/flavia-marrone.jpeg",
    "committee/uday.jpg": "https://www.aimlsystems.org/2023/wp-content/uploads/2023/05/uday_desai.png",
    "committee/gvenkatesh.jpg": "https://www.aimlsystems.org/2023/wp-content/uploads/2023/05/g_venkatesh.png",
    "committee/anurag.jpg": "https://www.aimlsystems.org/2023/wp-content/uploads/2023/05/anurag-kumar.png",
    "committee/huzursaran.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2024/01/huzur_saran.jpg",
    "committee/supratik.jpg": "https://www.aimlsystems.org/2026/wp-content/uploads/2025/07/Supratik.webp",
}

def migrate():
    os.makedirs(os.path.join(DOWNLOAD_DIR, "committee"), exist_ok=True)
    os.makedirs(os.path.join(DOWNLOAD_DIR, "speakers"), exist_ok=True)

    print(f"🚀 Starting Migration of {len(assets)} assets...")

    for filename, url in assets.items():
        local_path = os.path.join(DOWNLOAD_DIR, filename)
        
        # 1. Download
        try:
            r = requests.get(url, timeout=10)
            if r.status_code == 200:
                with open(local_path, "wb") as f:
                    f.write(r.content)
                print(f"✅ Downloaded: {filename}")
                
                # 2. Upload (Optional: If Firebase CLI is present)
                # cmd = f"firebase storage:upload {local_path} {filename} --bucket {BUCKET_NAME}"
                # subprocess.run(cmd, shell=True)
            else:
                print(f"❌ Failed URL: {url} (Status: {r.status_code})")
        except Exception as e:
            print(f"⚠️ Error with {filename}: {e}")

    print("\n🎉 All assets downloaded to 'conference_assets/'.")
    print(f"To upload automatically to Firebase, run:")
    print(f"gsutil -m cp -r {DOWNLOAD_DIR}/* gs://{BUCKET_NAME}/")

if __name__ == "__main__":
    migrate()
