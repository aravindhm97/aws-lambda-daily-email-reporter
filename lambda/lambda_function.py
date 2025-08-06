import json
import requests
import boto3
from datetime import datetime, timezone
import os
import shutil
import pytz
from string import Template

# Initialize clients
ses = boto3.client('ses')

def get_template():
    src = 'report.html'
    dst = '/tmp/report.html'
    if not os.path.exists(dst):
        if not os.path.exists(src):
            raise FileNotFoundError(f"Template {src} not found")
        shutil.copy(src, dst)
    with open(dst, 'r') as f:
        return f.read()

def fetch_user_repos(username):
    url = f"https://api.github.com/users/{username}/repos"
    params = {'sort': 'created', 'direction': 'desc', 'per_page': 100}
    response = requests.get(url, params=params)
    if response.status_code != 200:
        raise Exception(f"GitHub API Error: {response.status_code}")
    return response.json()

def generate_summary(repos):
    total_repos = len(repos)
    total_stars = sum(r['stargazers_count'] for r in repos)
    top_repo = max(repos, key=lambda r: r['stargazers_count']) if repos else None
    newest_repo = max(repos, key=lambda r: r['created_at']) if repos else None

    if newest_repo:
        created_at = datetime.fromisoformat(newest_repo['created_at'].replace('Z', '+00:00'))
        now = datetime.now(pytz.UTC)
        newest_repo_age = (now - created_at).days
    else:
        newest_repo_age = 0

    language_count = {}
    for repo in repos:
        lang = repo['language']
        if lang:
            language_count[lang] = language_count.get(lang, 0) + 1
    top_language = max(language_count, key=language_count.get) if language_count else "Unknown"

    avatar_url = repos[0]['owner']['avatar_url'] if repos else "https://github.com/default.png"
    username = repos[0]['owner']['login'] if repos else "User"

    return {
        "username": username,
        "total_repos": total_repos,
        "total_stars": total_stars,
        "top_repo_name": top_repo['name'] if top_repo else "N/A",
        "top_repo_stars": top_repo['stargazers_count'] if top_repo else 0,
        "newest_repo_name": newest_repo['name'] if newest_repo else "N/A",
        "newest_repo_age": newest_repo_age,
        "top_language": top_language,
        "avatar_url": avatar_url
    }

def lambda_handler(event, context):
    try:
        # Get config
        github_username = os.getenv('GITHUB_USERNAME', 'aravindhm97')
        sender = os.getenv('SENDER_EMAIL')
        recipient_emails = [e.strip() for e in os.getenv('RECIPIENT_EMAILS', '').split(',') if e.strip()]
        report_freq = os.getenv('REPORT_FREQUENCY', 'Weekly').title()

        if not sender:
            raise ValueError("SENDER_EMAIL not set")
        if not recipient_emails:
            raise ValueError("No recipient emails")

        # Get local time
        tz_name = os.getenv('DISPLAY_TIMEZONE', 'Asia/Kolkata')
        date_format = os.getenv('DISPLAY_DATE_FORMAT', '%B %d, %Y')
        try:
            tz = pytz.timezone(tz_name)
        except Exception:
            tz = pytz.UTC
        now = datetime.now(tz)
        formatted_date = now.strftime(date_format)
        formatted_time = now.strftime("%I:%M %p")
        tz_label = tz_name.split('/')[-1].replace('_', ' ')

        # Fetch data
        repos = fetch_user_repos(github_username)
        report_data = generate_summary(repos)

        # Add time info
        report_data.update({
            "date": formatted_date,
            "time": formatted_time,
            "timezone": tz_label,
            "frequency": report_freq
        })

        # Load template
        html_template = get_template()
        for key, value in report_data.items():
            html_template = html_template.replace(f'${key}', str(value))
            html_template = html_template.replace(f'${{{key}}}', str(value))

        # Send email
        ses.send_email(
            Source=sender,
            Destination={'ToAddresses': recipient_emails},
            Message={
                'Subject': {'Data': f'📊 GitHub {report_freq} Report – {formatted_date}'},
                'Body': {'Html': {'Data': html_template}}
            }
        )

        return {'statusCode': 200, 'body': json.dumps(f"Report sent to {len(recipient_emails)} recipients!")}

    except Exception as e:
        print(f"Error: {str(e)}")
        raise
