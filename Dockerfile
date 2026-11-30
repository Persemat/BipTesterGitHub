# ---------------------------------------------------------------------------
# Covers the Python side of the project (parsing, path generation, Botium
# translation, the full pytest suite). The Node.js side (proxy.js, Botium CLI
# itself) is intentionally NOT baked in here: it's only needed for the live
# E2E run (run_e2e.py), which depends on ngrok + real Infobip credentials and
# is out of scope for this container (and for CI).
#
# Build:   docker build -t bipTestingFramework .
# Test:    docker run --rm bipTestingFramework
# Generate (mount a chatbots/ folder with your export, and an output folder):
#   docker run --rm -v "$(pwd)/chatbots:/app/chatbots" \
#                    -v "$(pwd)/out:/app/botium/spec/generated_tests" \
#                    bipTestingFramework python main.py --bot chatbots/Sage_chatbot.json --no-render
# ---------------------------------------------------------------------------

FROM python:3.12-slim

WORKDIR /app

# graphviz is a *system* binary required by the python `graphviz` package
# (ChatbotRenderer) to actually render the .dot graph to an image/pdf.
# Installing it here means --no-render can be dropped if you want the real
# rendering step to work inside the container too.
RUN apt-get update -qq \
    && apt-get install -y --no-install-recommends graphviz \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# Default command runs the whole unit/integration suite -- this is what both
# a local `docker run` and the GitLab CI job below rely on.
CMD ["pytest", "tests/", "-v"]
