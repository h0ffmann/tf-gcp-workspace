import os
from googleapiclient.discovery import build
from googleapiclient.errors import HttpError
from google.oauth2 import service_account

SCOPES = [
    'https://www.googleapis.com/auth/documents.readonly',
    'https://www.googleapis.com/auth/drive.readonly',
    'https://www.googleapis.com/auth/spreadsheets.readonly'
]

def get_credentials():
    """
    Load service account credentials from the generated credentials file.
    """
    credentials_path = './service-account-credentials.json'

    if not os.path.exists(credentials_path):
        print('❌ Service account credentials file not found.')
        print(f'   Expected location: {credentials_path}')
        print('   Make sure you have deployed the Terraform infrastructure.')
        return None

    try:
        credentials = service_account.Credentials.from_service_account_file(
            credentials_path, scopes=SCOPES)
        print('✅ Service account credentials loaded successfully.')
        return credentials
    except Exception as e:
        print(f'❌ Error loading credentials: {e}')
        return None

def read_document_content(document_id):
    """
    Reads and prints the content of a Google Docs document as Markdown.
    First, it checks the file's MIME type to ensure it's a native Google Doc.
    """
    credentials = get_credentials()
    if not credentials:
        return

    try:
        # Build the Google Drive API service to check metadata first
        drive_service = build('drive', 'v3', credentials=credentials)

        print(f"🔍 Checking file type for Document ID: {document_id}...")
        file_metadata = drive_service.files().get(fileId=document_id, fields='mimeType, name').execute()
        mime_type = file_metadata.get('mimeType')
        file_name = file_metadata.get('name')

        if mime_type == 'application/vnd.google-apps.document':
            print(f"✅ '{file_name}' is a native Google Doc. Proceeding to read content...")
            # Build the Google Docs API service
            docs_service = build('docs', 'v1', credentials=credentials)

            # Retrieve the document
            document = docs_service.documents().get(documentId=document_id).execute()

            print(f"✅ Successfully accessed document: {document.get('title', 'Untitled')}")
            print(f"📄 Document ID: {document_id}")

            # Extract and print content as Markdown
            content = document.get('body', {}).get('content', [])
            print(f"📝 Document has {len(content)} content elements")

            print("\n📖 Full document content (Markdown format):")
            markdown_output = []
            for value in content:
                if 'paragraph' in value:
                    paragraph = value.get('paragraph')
                    elements = paragraph.get('elements')

                    line = ''
                    for elem in elements:
                        text_run = elem.get('textRun')
                        if text_run:
                            text_content = text_run.get('content')
                            text_style = text_run.get('textStyle', {})

                            if text_style.get('bold'):
                                text_content = f"**{text_content}**"
                            if text_style.get('italic'):
                                text_content = f"*{text_content}*"

                            line += text_content

                    # Handle headings
                    paragraph_style = paragraph.get('paragraphStyle', {})
                    named_style = paragraph_style.get('namedStyleType')
                    if named_style == 'HEADING_1':
                        line = f"# {line}"
                    elif named_style == 'HEADING_2':
                        line = f"## {line}"
                    elif named_style == 'HEADING_3':
                        line = f"### {line}"

                    # Handle lists
                    bullet = paragraph.get('bullet')
                    if bullet:
                        # This is a simplified list representation
                        line = f"- {line}"

                    markdown_output.append(line)

            print('\n'.join(markdown_output))

        else:
            print(f"⚠️ '{file_name}' is not a native Google Doc (MIME type: {mime_type}).")
            print("   The Google Docs API cannot read this file type directly.")
            print("   To access its content, you would need to use the Google Drive API to download it.")

    except HttpError as error:
        if error.resp.status == 403:
            print(f"❌ Access denied to document {document_id}")
            print("   Make sure the document is shared with the service account email.")
            print("   Run 'terraform output service_account_email' to get the email.")
        else:
            print(f"❌ An error occurred: {error}")
    except Exception as e:
        print(f"❌ Unexpected error: {e}")

def test_drive_access():
    """Test Google Drive API access"""
    credentials = get_credentials()
    if not credentials:
        return

    try:
        service = build('drive', 'v3', credentials=credentials)

        # List files shared with the service account
        results = service.files().list(
            q="sharedWithMe=true",
            pageSize=10,
            fields="nextPageToken, files(id, name, mimeType)"
        ).execute()

        items = results.get('files', [])

        if not items:
            print('📁 No shared files found in Google Drive.')
            print('   Ask clients to share documents with the service account email.')
        else:
            print(f'📁 Found {len(items)} shared files:')
            for item in items:
                print(f"   • {item['name']} ({item['mimeType']})")

    except HttpError as error:
        print(f"❌ Drive API error: {error}")
    except Exception as e:
        print(f"❌ Unexpected error: {e}")

if __name__ == '__main__':
    print("🔍 Testing Google Workspace API access with service account...")
    print()

    # Test Drive access first
    print("1. Testing Google Drive access:")
    test_drive_access()
    print()

    # Test document access if ID provided
    doc_id = os.environ.get('GOOGLE_DOC_ID')
    if not doc_id:
        print('2. Document test skipped - GOOGLE_DOC_ID not set.')
        print('   To test specific document access:')
        print("   export GOOGLE_DOC_ID='your-document-id'")
        print("   python scripts/test_integration.py")
    else:
        print("2. Testing Google Docs access:")
        read_document_content(doc_id)

    print()
    print("💡 Service Account Email (share documents with this):")
    print("   Run: terraform output service_account_email")
