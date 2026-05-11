from flask import Flask, jsonify, request
from flask_cors import CORS
from dotenv import load_dotenv
import requests
import os
import json
import joblib
from datetime import datetime, timezone

import firebase_admin
from firebase_admin import credentials, firestore

load_dotenv()

app = Flask(__name__)
CORS(app)

# Urdu aur emojis ke liye
app.config["JSON_AS_ASCII"] = False
app.json.ensure_ascii = False

PAGE_ACCESS_TOKEN = os.getenv("PAGE_ACCESS_TOKEN")
PAGE_ID = os.getenv("PAGE_ID")

sentiment_model = joblib.load("sentiment_model.pkl")

# Firebase Firestore setup
firebase_service_account = os.getenv("FIREBASE_SERVICE_ACCOUNT")

if not firebase_admin._apps:
    if not firebase_service_account:
        raise RuntimeError("FIREBASE_SERVICE_ACCOUNT environment variable is missing.")

    cred_dict = json.loads(firebase_service_account)
    cred = credentials.Certificate(cred_dict)
    firebase_admin.initialize_app(cred)

db = firestore.client()


@app.route("/")
def home():
    return "SocialShield backend is running"


@app.route("/health", methods=["GET"])
def health_check():
    return jsonify({
        "success": True,
        "backend": "connected",
        "ai_model": "loaded",
        "firebase": "connected",
        "page_id": PAGE_ID,
        "status": "ok"
    })


def get_post_title(post_message):
    if not post_message or not post_message.strip():
        return "No post text"
    return post_message.strip().split("\n")[0]


def get_facebook_error_response(data):
    if "error" not in data:
        return None

    error = data.get("error", {})
    message = error.get("message", "")
    code = error.get("code")
    subcode = error.get("error_subcode")

    error_type = "facebook_api_error"

    if code == 190:
        error_type = "token_expired_or_invalid"
    elif code == 200:
        error_type = "permission_error"

    return {
        "success": False,
        "error_type": error_type,
        "message": message,
        "code": code,
        "error_subcode": subcode,
        "facebook_error": error
    }


def analyze_sentiment_details(text):
    if not text or not text.strip():
        return "neutral", 1.0, "low"

    prediction = sentiment_model.predict([text])[0]
    confidence = 0.0

    if hasattr(sentiment_model, "predict_proba"):
        probabilities = sentiment_model.predict_proba([text])[0]
        classes = list(sentiment_model.classes_)

        if prediction in classes:
            index = classes.index(prediction)
            confidence = float(probabilities[index])
        else:
            confidence = float(max(probabilities))
    else:
        confidence = 1.0

    confidence = round(confidence, 2)

    text_lower = text.lower()

    high_risk_words = [
        "scam", "fraud", "fake", "hate", "worst", "trash", "useless",
        "bakwas", "bura", "kharab", "spam",
        "فراڈ", "جعلی", "بکواس", "خراب", "نفرت", "غلط"
    ]

    if prediction == "negative":
        if confidence >= 0.80:
            risk_level = "high"
        elif confidence >= 0.55:
            risk_level = "medium"
        else:
            risk_level = "low"

        for word in high_risk_words:
            if word in text_lower:
                risk_level = "high"
                break
    else:
        risk_level = "low"

    return prediction, confidence, risk_level


def analyze_sentiment(text):
    sentiment, confidence, risk_level = analyze_sentiment_details(text)
    return sentiment


def save_moderation_history(record):
    try:
        comment_id = record.get("comment_id")

        if not comment_id:
            return False

        record["updated_at"] = datetime.now(timezone.utc).isoformat()

        db.collection("moderation_history").document(comment_id).set(record, merge=True)

        return True

    except Exception as e:
        print("Firebase history save error:", e)
        return False


# ==========================================================
# Facebook Login / Dynamic Page Helper Functions + Routes
# ==========================================================

def build_comments_from_page(page_id, page_access_token):
    url = f"https://graph.facebook.com/v24.0/{page_id}/feed"

    params = {
        "access_token": page_access_token,
        "fields": "id,message,created_time,comments.limit(50){id,message,created_time,from,can_hide,is_hidden}",
        "limit": 25
    }

    try:
        response = requests.get(url, params=params, timeout=20)
        data = response.json()

        clean_error = get_facebook_error_response(data)
        if clean_error:
            return None, clean_error, response.status_code

        all_comments = []

        for post in data.get("data", []):
            post_id = post.get("id")
            post_message = post.get("message", "")
            post_title = get_post_title(post_message)
            post_created_time = post.get("created_time")

            comments = post.get("comments", {}).get("data", [])

            for comment in comments:
                comment_text = comment.get("message", "")
                sentiment, confidence, risk_level = analyze_sentiment_details(comment_text)

                all_comments.append({
                    "post_id": post_id,
                    "post_message": post_message,
                    "post_title": post_title,
                    "post_created_time": post_created_time,
                    "comment_id": comment.get("id"),
                    "message": comment_text,
                    "created_time": comment.get("created_time"),
                    "from": comment.get("from", {}).get("name", "Unknown"),
                    "can_hide": comment.get("can_hide"),
                    "is_hidden": comment.get("is_hidden"),
                    "sentiment": sentiment,
                    "confidence": confidence,
                    "risk_level": risk_level
                })

        return all_comments, None, 200

    except requests.exceptions.Timeout:
        return None, {
            "success": False,
            "error_type": "facebook_api_timeout",
            "message": "Facebook API timeout. Please try again."
        }, 504

    except Exception as e:
        return None, {
            "success": False,
            "error_type": "server_error",
            "message": str(e)
        }, 500


@app.route("/facebook/pages", methods=["POST"])
def get_facebook_pages():
    body = request.get_json() or {}
    user_access_token = body.get("user_access_token")

    if not user_access_token:
        return jsonify({
            "success": False,
            "message": "user_access_token is required"
        }), 400

    url = "https://graph.facebook.com/v24.0/me/accounts"

    params = {
        "access_token": user_access_token,
        "fields": "id,name,access_token,tasks,picture{url}"
    }

    try:
        response = requests.get(url, params=params, timeout=20)
        data = response.json()

        clean_error = get_facebook_error_response(data)
        if clean_error:
            return jsonify(clean_error), response.status_code

        pages = []

        for page in data.get("data", []):
            picture_url = None

            if page.get("picture"):
                picture_url = page.get("picture", {}).get("data", {}).get("url")

            pages.append({
                "id": page.get("id"),
                "name": page.get("name"),
                "access_token": page.get("access_token"),
                "tasks": page.get("tasks", []),
                "picture": picture_url
            })

        return jsonify({
            "success": True,
            "total": len(pages),
            "pages": pages
        }), 200

    except requests.exceptions.Timeout:
        return jsonify({
            "success": False,
            "message": "Facebook API timeout while fetching pages"
        }), 504

    except Exception as e:
        return jsonify({
            "success": False,
            "message": str(e)
        }), 500


@app.route("/fetch-comments-dynamic", methods=["POST"])
def fetch_comments_dynamic():
    body = request.get_json() or {}

    page_id = body.get("page_id")
    page_access_token = body.get("page_access_token")

    if not page_id or not page_access_token:
        return jsonify({
            "success": False,
            "message": "page_id and page_access_token are required"
        }), 400

    comments, error, status_code = build_comments_from_page(page_id, page_access_token)

    if error:
        return jsonify(error), status_code

    return jsonify(comments), 200


@app.route("/hide-comment-dynamic", methods=["POST"])
def hide_comment_dynamic():
    body = request.get_json() or {}

    comment_id = body.get("comment_id")
    page_access_token = body.get("page_access_token")

    if not comment_id or not page_access_token:
        return jsonify({
            "success": False,
            "message": "comment_id and page_access_token are required"
        }), 400

    url = f"https://graph.facebook.com/v24.0/{comment_id}"

    params = {
        "is_hidden": "true",
        "access_token": page_access_token
    }

    try:
        response = requests.post(url, params=params, timeout=20)
        result = response.json()

        action = "hide_failed"

        if result.get("success") is True:
            action = "hidden"
        else:
            error = result.get("error", {})
            error_code = error.get("code")
            error_subcode = error.get("error_subcode")
            error_message = error.get("message", "")

            if error_subcode == 1446036:
                action = "already_marked_spam"
            elif error_code == 200:
                action = "permission_denied"
            elif "already" in error_message.lower():
                action = "already_processed"

        history_record = {
            "comment_id": comment_id,
            "post_id": body.get("post_id"),
            "post_title": body.get("post_title", "Facebook Login page"),
            "comment_message": body.get("comment_message"),
            "from_name": body.get("from_name", "Unknown"),
            "sentiment": body.get("sentiment", "negative"),
            "confidence": body.get("confidence"),
            "risk_level": body.get("risk_level", "high"),
            "action": action,
            "can_hide": body.get("can_hide"),
            "is_hidden": action in ["hidden", "already_marked_spam", "already_processed"],
            "source": "facebook_login_manual_hide",
            "created_time": body.get("created_time"),
            "moderated_at": datetime.now(timezone.utc).isoformat(),
            "facebook_response": result
        }

        save_moderation_history(history_record)

        return jsonify({
            "success": result.get("success", False),
            "action": action,
            "facebook_response": result
        }), 200

    except requests.exceptions.Timeout:
        return jsonify({
            "success": False,
            "message": "Facebook API timeout while hiding comment"
        }), 504

    except Exception as e:
        return jsonify({
            "success": False,
            "message": str(e)
        }), 500


@app.route("/moderate-comments-dynamic", methods=["POST"])
def moderate_comments_dynamic():
    body = request.get_json() or {}

    page_id = body.get("page_id")
    page_access_token = body.get("page_access_token")

    if not page_id or not page_access_token:
        return jsonify({
            "success": False,
            "message": "page_id and page_access_token are required"
        }), 400

    comments, error, status_code = build_comments_from_page(page_id, page_access_token)

    if error:
        return jsonify(error), status_code

    results = []

    for comment in comments:
        comment_id = comment.get("comment_id")
        comment_text = comment.get("message", "")
        sentiment = comment.get("sentiment")
        confidence = comment.get("confidence")
        risk_level = comment.get("risk_level")
        can_hide = comment.get("can_hide")
        is_hidden = comment.get("is_hidden")

        action = "no_action"
        hide_result = None

        if sentiment == "negative":
            if is_hidden is True:
                action = "already_hidden"

            elif can_hide is False:
                action = "cannot_hide"

            else:
                hide_url = f"https://graph.facebook.com/v24.0/{comment_id}"

                hide_params = {
                    "is_hidden": "true",
                    "access_token": page_access_token
                }

                try:
                    hide_response = requests.post(hide_url, params=hide_params, timeout=20)
                    hide_result = hide_response.json()

                    if hide_result.get("success") is True:
                        action = "hidden"
                    else:
                        error_data = hide_result.get("error", {})
                        error_code = error_data.get("code")
                        error_subcode = error_data.get("error_subcode")
                        error_message = error_data.get("message", "")

                        if error_subcode == 1446036:
                            action = "already_marked_spam"
                        elif error_code == 200:
                            action = "permission_denied"
                        elif "already" in error_message.lower():
                            action = "already_processed"
                        else:
                            action = "hide_failed"

                except requests.exceptions.Timeout:
                    action = "facebook_api_timeout"

                except Exception as e:
                    action = "server_error"
                    hide_result = {"error": str(e)}

        history_record = {
            "comment_id": comment_id,
            "post_id": comment.get("post_id"),
            "post_title": comment.get("post_title"),
            "comment_message": comment_text,
            "from_name": comment.get("from", "Unknown"),
            "sentiment": sentiment,
            "confidence": confidence,
            "risk_level": risk_level,
            "action": action,
            "can_hide": can_hide,
            "is_hidden": is_hidden,
            "source": "facebook_login_auto_moderation",
            "created_time": comment.get("created_time"),
            "moderated_at": datetime.now(timezone.utc).isoformat(),
            "facebook_response": hide_result
        }

        if sentiment == "negative":
            save_moderation_history(history_record)

        results.append({
            **comment,
            "action": action,
            "facebook_response": hide_result
        })

    return jsonify(results), 200


# ==========================================================
# Existing Fixed Page Routes
# ==========================================================

@app.route("/fetch-comments", methods=["GET"])
def fetch_comments():
    url = f"https://graph.facebook.com/v24.0/{PAGE_ID}/feed"

    params = {
        "access_token": PAGE_ACCESS_TOKEN,
        "fields": "id,message,created_time,comments.limit(50){id,message,created_time,from,can_hide,is_hidden}",
        "limit": 25
    }

    try:
        response = requests.get(url, params=params, timeout=20)
        data = response.json()
    except requests.exceptions.Timeout:
        return jsonify({
            "success": False,
            "error_type": "facebook_api_timeout",
            "message": "Facebook API timeout. Please try again."
        }), 504
    except Exception as e:
        return jsonify({
            "success": False,
            "error_type": "server_error",
            "message": str(e)
        }), 500

    clean_error = get_facebook_error_response(data)
    if clean_error:
        return jsonify(clean_error)

    all_comments = []

    for post in data.get("data", []):
        post_id = post.get("id")
        post_message = post.get("message", "")
        post_title = get_post_title(post_message)
        post_created_time = post.get("created_time")

        comments = post.get("comments", {}).get("data", [])

        for comment in comments:
            comment_text = comment.get("message", "")
            sentiment, confidence, risk_level = analyze_sentiment_details(comment_text)

            all_comments.append({
                "post_id": post_id,
                "post_message": post_message,
                "post_title": post_title,
                "post_created_time": post_created_time,
                "comment_id": comment.get("id"),
                "message": comment_text,
                "created_time": comment.get("created_time"),
                "from": comment.get("from", {}).get("name", "Unknown"),
                "can_hide": comment.get("can_hide"),
                "is_hidden": comment.get("is_hidden"),
                "sentiment": sentiment,
                "confidence": confidence,
                "risk_level": risk_level
            })

    return jsonify(all_comments)


@app.route("/hide-comment", methods=["POST"])
def hide_comment():
    body = request.get_json()

    if not body:
        return jsonify({
            "success": False,
            "message": "JSON body is required"
        })

    comment_id = body.get("comment_id")

    if not comment_id:
        return jsonify({
            "success": False,
            "message": "comment_id is required"
        })

    url = f"https://graph.facebook.com/v24.0/{comment_id}"

    params = {
        "is_hidden": "true",
        "access_token": PAGE_ACCESS_TOKEN
    }

    response = requests.post(url, params=params)
    result = response.json()

    action = "hide_failed"

    if result.get("success") is True:
        action = "hidden"
    else:
        error = result.get("error", {})
        error_code = error.get("code")
        error_subcode = error.get("error_subcode")
        error_message = error.get("message", "")

        if error_subcode == 1446036:
            action = "already_marked_spam"
        elif error_code == 200:
            action = "permission_denied"
        elif "already" in error_message.lower():
            action = "already_processed"

    history_record = {
        "comment_id": comment_id,
        "post_id": None,
        "post_title": "Manual hide",
        "comment_message": None,
        "from_name": "Unknown",
        "sentiment": "negative",
        "confidence": None,
        "risk_level": "high",
        "action": action,
        "can_hide": None,
        "is_hidden": action in ["hidden", "already_marked_spam", "already_processed"],
        "source": "manual_hide",
        "created_time": None,
        "moderated_at": datetime.now(timezone.utc).isoformat(),
        "facebook_response": result
    }

    save_moderation_history(history_record)

    return jsonify({
        "success": result.get("success", False),
        "action": action,
        "facebook_response": result
    })


@app.route("/moderate-comments", methods=["GET"])
def moderate_comments():
    url = f"https://graph.facebook.com/v24.0/{PAGE_ID}/feed"

    params = {
        "access_token": PAGE_ACCESS_TOKEN,
        "fields": "id,message,created_time,comments.limit(50){id,message,created_time,from,can_hide,is_hidden}",
        "limit": 25
    }

    response = requests.get(url, params=params)
    data = response.json()

    clean_error = get_facebook_error_response(data)
    if clean_error:
        return jsonify(clean_error)

    results = []

    for post in data.get("data", []):
        post_id = post.get("id")
        post_message = post.get("message", "")
        post_title = get_post_title(post_message)

        comments = post.get("comments", {}).get("data", [])

        for comment in comments:
            comment_id = comment.get("id")
            comment_text = comment.get("message", "")

            sentiment, confidence, risk_level = analyze_sentiment_details(comment_text)

            can_hide = comment.get("can_hide")
            is_hidden = comment.get("is_hidden")

            action = "no_action"
            hide_result = None

            if sentiment == "negative":

                if is_hidden is True:
                    action = "already_hidden"

                elif can_hide is False:
                    action = "cannot_hide"

                else:
                    hide_url = f"https://graph.facebook.com/v24.0/{comment_id}"

                    hide_params = {
                        "is_hidden": "true",
                        "access_token": PAGE_ACCESS_TOKEN
                    }

                    hide_response = requests.post(hide_url, params=hide_params)
                    hide_result = hide_response.json()

                    if hide_result.get("success") is True:
                        action = "hidden"

                    else:
                        error = hide_result.get("error", {})
                        error_code = error.get("code")
                        error_subcode = error.get("error_subcode")
                        error_message = error.get("message", "")

                        if error_subcode == 1446036:
                            action = "already_marked_spam"

                        elif error_code == 200:
                            action = "permission_denied"

                        elif "already" in error_message.lower():
                            action = "already_processed"

                        else:
                            action = "hide_failed"

            history_record = {
                "comment_id": comment_id,
                "post_id": post_id,
                "post_title": post_title,
                "comment_message": comment_text,
                "from_name": comment.get("from", {}).get("name", "Unknown"),
                "sentiment": sentiment,
                "confidence": confidence,
                "risk_level": risk_level,
                "action": action,
                "can_hide": can_hide,
                "is_hidden": is_hidden,
                "source": "auto_moderation",
                "created_time": comment.get("created_time"),
                "moderated_at": datetime.now(timezone.utc).isoformat(),
                "facebook_response": hide_result
            }

            if sentiment == "negative":
                save_moderation_history(history_record)

            results.append({
                "comment_id": comment_id,
                "post_id": post_id,
                "post_title": post_title,
                "message": comment_text,
                "from": comment.get("from", {}).get("name", "Unknown"),
                "sentiment": sentiment,
                "confidence": confidence,
                "risk_level": risk_level,
                "can_hide": can_hide,
                "is_hidden": is_hidden,
                "action": action,
                "facebook_response": hide_result
            })

    return jsonify(results)


@app.route("/moderation-history", methods=["GET"])
def get_moderation_history():
    try:
        docs = (
            db.collection("moderation_history")
            .order_by("updated_at", direction=firestore.Query.DESCENDING)
            .stream()
        )

        history = []

        for doc in docs:
            item = doc.to_dict()
            item["id"] = doc.id
            history.append(item)

        return jsonify({
            "success": True,
            "total": len(history),
            "history": history
        })

    except Exception as e:
        return jsonify({
            "success": False,
            "message": str(e)
        })


@app.route("/history-summary", methods=["GET"])
def history_summary():
    try:
        docs = db.collection("moderation_history").stream()

        total = 0
        hidden = 0
        already_hidden = 0
        cannot_hide = 0
        permission_denied = 0
        already_marked_spam = 0
        failed = 0
        high_risk = 0
        medium_risk = 0
        low_risk = 0

        for doc in docs:
            total += 1
            item = doc.to_dict()
            action = item.get("action")
            risk_level = item.get("risk_level")

            if action == "hidden":
                hidden += 1
            elif action == "already_hidden":
                already_hidden += 1
            elif action == "cannot_hide":
                cannot_hide += 1
            elif action == "permission_denied":
                permission_denied += 1
            elif action == "already_marked_spam":
                already_marked_spam += 1
            elif action == "hide_failed":
                failed += 1

            if risk_level == "high":
                high_risk += 1
            elif risk_level == "medium":
                medium_risk += 1
            elif risk_level == "low":
                low_risk += 1

        return jsonify({
            "success": True,
            "total_history": total,
            "hidden": hidden,
            "already_hidden": already_hidden,
            "cannot_hide": cannot_hide,
            "permission_denied": permission_denied,
            "already_marked_spam": already_marked_spam,
            "failed": failed,
            "high_risk": high_risk,
            "medium_risk": medium_risk,
            "low_risk": low_risk
        })

    except Exception as e:
        return jsonify({
            "success": False,
            "message": str(e)
        })


@app.route("/clear-history", methods=["DELETE"])
def clear_history():
    try:
        docs = db.collection("moderation_history").stream()

        deleted = 0

        for doc in docs:
            doc.reference.delete()
            deleted += 1

        return jsonify({
            "success": True,
            "message": "Moderation history cleared",
            "deleted": deleted
        })

    except Exception as e:
        return jsonify({
            "success": False,
            "message": str(e)
        })

@app.route("/delete-comment-dynamic", methods=["POST"])
def delete_comment_dynamic():
    body = request.get_json() or {}

    comment_id = body.get("comment_id")
    page_access_token = body.get("page_access_token")

    if not comment_id or not page_access_token:
        return jsonify({
            "success": False,
            "message": "comment_id and page_access_token are required"
        }), 400

    url = f"https://graph.facebook.com/v24.0/{comment_id}"

    params = {
        "access_token": page_access_token
    }

    try:
        response = requests.delete(url, params=params, timeout=20)
        result = response.json()

        action = "delete_failed"

        if result.get("success") is True:
            action = "deleted"
        else:
            error = result.get("error", {})
            error_code = error.get("code")
            error_message = error.get("message", "")

            if error_code == 200:
                action = "permission_denied"
            elif "does not exist" in error_message.lower():
                action = "already_deleted"
            elif "unsupported delete request" in error_message.lower():
                action = "delete_not_allowed"

        history_record = {
            "comment_id": comment_id,
            "post_id": body.get("post_id"),
            "post_title": body.get("post_title", "Facebook Post"),
            "comment_message": body.get("comment_message"),
            "from_name": body.get("from_name", "Unknown"),
            "sentiment": body.get("sentiment", "negative"),
            "confidence": body.get("confidence"),
            "risk_level": body.get("risk_level", "high"),
            "action": action,
            "can_hide": body.get("can_hide"),
            "is_hidden": True if action in ["deleted", "already_deleted"] else body.get("is_hidden"),
            "source": "manual_delete",
            "created_time": body.get("created_time"),
            "moderated_at": datetime.now(timezone.utc).isoformat(),
            "facebook_response": result
        }

        save_moderation_history(history_record)

        return jsonify({
            "success": result.get("success", False),
            "action": action,
            "facebook_response": result
        }), 200

    except requests.exceptions.Timeout:
        return jsonify({
            "success": False,
            "message": "Facebook API timeout while deleting comment"
        }), 504

    except Exception as e:
        return jsonify({
            "success": False,
            "message": str(e)
        }), 500

if __name__ == "__main__":
    port = int(os.environ.get("PORT", 5000))
    app.run(host="0.0.0.0", port=port, debug=True)