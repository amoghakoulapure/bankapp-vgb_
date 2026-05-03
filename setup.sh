#!/usr/bin/env zsh
# ============================================================
#  BankApp Setup Script for Mac
#  Installs Maven (if needed), downloads Tomcat 10, builds
#  the WAR, deploys it, and opens the browser.
#
#  Usage:  chmod +x setup.sh && ./setup.sh
# ============================================================

set -e

TOMCAT_VERSION="10.1.24"
TOMCAT_URL="https://archive.apache.org/dist/tomcat/tomcat-10/v${TOMCAT_VERSION}/bin/apache-tomcat-${TOMCAT_VERSION}.tar.gz"
TOMCAT_DIR="$(pwd)/tomcat"
PROJECT_DIR="$(pwd)"
WAR_NAME="BankApp.war"

# ── Colours ───────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; NC='\033[0m'

info()    { echo -e "${CYAN}[INFO]${NC}  $1"; }
success() { echo -e "${GREEN}[OK]${NC}    $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $1"; }
error()   { echo -e "${RED}[ERR]${NC}   $1" && exit 1; }

echo -e "\n${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║      BankApp — Setup & Deploy          ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}\n"

# ── 1. Check Java 17+ ────────────────────────────────────────
info "Checking Java..."
if ! command -v java &>/dev/null; then
    error "Java not found. Install Temurin JDK 21 from https://adoptium.net"
fi
JAVA_VER=$(java -version 2>&1 | head -1 | awk -F '"' '{print $2}' | cut -d'.' -f1)
if [ "$JAVA_VER" -lt 17 ] 2>/dev/null; then
    warn "Java $JAVA_VER found; Java 17+ recommended. Continuing anyway..."
else
    success "Java $JAVA_VER found."
fi

# ── 2. Check/Install Maven ───────────────────────────────────
info "Checking Maven..."
if command -v mvn &>/dev/null; then
    success "Maven found: $(mvn -version 2>&1 | head -1)"
else
    warn "Maven not found. Attempting to install via Homebrew..."
    if command -v brew &>/dev/null; then
        brew install maven
        success "Maven installed."
    else
        # Manual download fallback
        info "Homebrew not found. Downloading Maven manually..."
        MVN_URL="https://archive.apache.org/dist/maven/maven-3/3.9.6/binaries/apache-maven-3.9.6-bin.tar.gz"
        curl -L "$MVN_URL" -o /tmp/maven.tar.gz
        tar -xzf /tmp/maven.tar.gz -C "$TOMCAT_DIR/.." 2>/dev/null || mkdir -p "$PROJECT_DIR/tools" && tar -xzf /tmp/maven.tar.gz -C "$PROJECT_DIR/tools"
        export PATH="$PROJECT_DIR/tools/apache-maven-3.9.6/bin:$PATH"
        success "Maven downloaded to tools/."
    fi
fi

# ── 3. Check db.properties ───────────────────────────────────
info "Checking db.properties..."
DB_PROPS="src/main/resources/db.properties"
if [ ! -f "$DB_PROPS" ]; then
    error "db.properties not found! Copy it from the project root and fill in your Supabase credentials."
fi
if grep -q "YOUR_PROJECT_REF" "$DB_PROPS"; then
    warn "db.properties still has placeholder values."
    echo -e "  ${YELLOW}→ Edit ${DB_PROPS} and set your real Supabase JDBC URL and password before running.${NC}"
    echo -e "  ${YELLOW}→ The app will build but won't connect to the DB until you fix db.properties.${NC}\n"
fi

# ── 4. Build WAR ────────────────────────────────────────────
info "Building project with Maven (mvn clean package)..."
mvn clean package -q
success "Build successful → target/${WAR_NAME}"

# ── 5. Download Tomcat 10 if not present ────────────────────
if [ ! -d "$TOMCAT_DIR" ]; then
    info "Downloading Apache Tomcat ${TOMCAT_VERSION}..."
    curl -L "$TOMCAT_URL" -o /tmp/tomcat.tar.gz
    mkdir -p "$TOMCAT_DIR"
    tar -xzf /tmp/tomcat.tar.gz -C "$TOMCAT_DIR" --strip-components=1
    chmod +x "$TOMCAT_DIR/bin/*.sh"
    success "Tomcat ${TOMCAT_VERSION} downloaded to ./tomcat/"
else
    success "Tomcat directory already present."
fi

# ── 6. Deploy WAR ────────────────────────────────────────────
info "Deploying WAR to Tomcat webapps..."
cp "target/${WAR_NAME}" "$TOMCAT_DIR/webapps/"
success "Deployed ${WAR_NAME}"

# ── 7. Start Tomcat ──────────────────────────────────────────
info "Starting Tomcat..."
export JAVA_HOME="${JAVA_HOME:-$(dirname $(dirname $(readlink -f $(which java))))}"
"$TOMCAT_DIR/bin/startup.sh"

echo ""
success "Tomcat started!"
echo -e "\n${GREEN}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  App is running at:                               ║${NC}"
echo -e "${GREEN}║  http://localhost:8080/BankApp/                   ║${NC}"
echo -e "${GREEN}║  Login: admin / admin123                          ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════╝${NC}\n"

# Open browser on Mac
sleep 3
open "http://localhost:8080/BankApp/" 2>/dev/null || true

echo -e "${CYAN}To stop Tomcat:  ${NC}$TOMCAT_DIR/bin/shutdown.sh"
echo -e "${CYAN}Tomcat logs:     ${NC}$TOMCAT_DIR/logs/catalina.out\n"
