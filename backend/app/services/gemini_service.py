"""Legacy Gemini-only service kept for compatibility.

Calls into :mod:`ai_service` which has provider selection logic.  The rest of the
codebase is encouraged to import directly from ``ai_service`` instead but
existing references still work.  """

from app.services.ai_service import generate_response, generate_summary

__all__ = ["generate_response", "generate_summary"]
