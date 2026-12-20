// Empacota o acesso ao omp-cef para permitir prévia normal no navegador.
window.cef = window.cef || {
    on(name, callback) {
        console.warn("[CEF mock] on:", name);
    },
    emit(name, ...args) {
        console.warn("[CEF mock] emit:", name, args);
    }
};

const $ = (selector) => document.querySelector(selector);

function aplicarEscalaResponsiva() {
    const escalaLargura = window.innerWidth / 1920;
    const escalaAltura = window.innerHeight / 1080;
    const escala = Math.max(0.72, Math.min(2, Math.min(escalaLargura, escalaAltura)));
    document.documentElement.style.setProperty("--hud-scale", escala.toFixed(3));
}

aplicarEscalaResponsiva();
window.addEventListener("resize", aplicarEscalaResponsiva);
window.addEventListener("orientationchange", aplicarEscalaResponsiva);
setInterval(aplicarEscalaResponsiva, 500);

const weaponIconFiles = Object.freeze({
    0: "weapons/0.svg",
    1: "weapons/1.svg",
    3: "weapons/3.svg",
    4: "weapons/4.svg",
    5: "weapons/5.svg",
    6: "weapons/6.svg",
    8: "weapons/8.svg",
    9: "weapons/9.svg",
    10: "weapons/10.svg",
    11: "weapons/11.svg",
    12: "weapons/12.svg",
    13: "weapons/13.svg",
    14: "weapons/14.svg",
    16: "weapons/16.svg",
    17: "weapons/17.svg",
    18: "weapons/18.svg",
    22: "weapons/22.svg",
    23: "weapons/23.svg",
    24: "weapons/24.svg",
    25: "weapons/25.svg",
    26: "weapons/26.svg",
    27: "weapons/27.svg",
    28: "weapons/28.svg",
    29: "weapons/29.svg",
    30: "weapons/30.svg",
    31: "weapons/31.svg",
    32: "weapons/32.svg",
    33: "weapons/33.svg",
    34: "weapons/34.svg",
    35: "weapons/35.svg",
    36: "weapons/36.svg",
    37: "weapons/37.svg",
    38: "weapons/38.svg",
    39: "weapons/39.svg",
    40: "weapons/40.svg",
    41: "weapons/41.svg",
    42: "weapons/42.svg",
    43: "weapons/43.svg",
    44: "weapons/44.svg",
    45: "weapons/45.svg",
    46: "weapons/46.svg"
});

function setWeaponIcon(weaponId) {
    const icon = $("#weaponIcon");
    const weaponHud = icon.closest(".weapon-hud");

    if (weaponId == null || !Number.isInteger(Number(weaponId)) || Number(weaponId) < 0) {
        weaponHud.style.opacity = "0";
        weaponHud.setAttribute("aria-hidden", "true");
        icon.innerHTML = "";
        return;
    }

    weaponHud.style.opacity = "1";
    weaponHud.setAttribute("aria-hidden", "false");
    const iconFile = weaponIconFiles[Number(weaponId)];
    icon.innerHTML = iconFile
        ? `<img src="${iconFile}" alt="Arma ${weaponId}">`
        : "";
}

function setStatus(name, percent) {
    const icon = document.querySelector(`[data-status="${name}"]`);
    if (!icon) return;

    const value = Math.max(0, Math.min(100, Math.round(percent)));
    icon.style.setProperty("--value", `${value}%`);

    const valueLabel = document.querySelector(`[data-value="${name}"]`);
    if (valueLabel) valueLabel.textContent = `${value}%`;
}

function setWantedLevel(level) {
    const wantedLevel = Math.max(0, Math.min(6, Math.round(Number(level) || 0)));
    const stars = document.querySelectorAll(".wanted-stars .star");
    stars.forEach((star, index) => {
        star.classList.toggle("is-active", index < wantedLevel);
    });
}

function formatMoney(value) {
    return String(Math.max(0, Number(value) || 0)).padStart(6, "0");
}

// Polling do omp-cef: usa os mesmos dados que alimentam o HUD nativo.
// Intervalo curto para atualização suave, igual ao comportamento visual nativo.
cef.emit("game:data:pollPlayerStats", true, 50);

cef.on("game:data:playerStats", (json) => {
    try {
        const dados = JSON.parse(json);

        const vida = dados.max_hp > 0
            ? Math.round((dados.hp / dados.max_hp) * 100)
            : 0;

        const colete = Math.max(0, Math.min(100, Math.round(dados.arm || 0)));
        const oxigenio = dados.breath > 100
            ? Math.max(0, Math.min(100, Math.round(dados.breath / 10)))
            : Math.max(0, Math.min(100, Math.round(dados.breath || 100)));

        setStatus("health", vida);
        setStatus("armor", colete);
        setStatus("oxygen", oxigenio);
        setWantedLevel(dados.wanted || 0);
        setWeaponIcon(dados.weapon || 0);

        $("#moneyValue").textContent = formatMoney(dados.money);
        $("#ammoValue").textContent = dados.weapon > 0
            ? `${dados.ammo || 0}${dados.max_ammo > 0 ? ` / ${dados.max_ammo}` : ""}`
            : "--";

        const radar = $("#radarPlayer");
        const direcao = Number(dados.heading || 0);
        radar.style.transform =
            `translate(-50%, -50%) rotate(${-direcao}deg)`;
    } catch (error) {
        console.warn("Falha ao sincronizar dados nativos do HUD:", error);
    }
});

// Dados críticos recebidos do servidor; o navegador não decide vida ou dinheiro.
cef.on("hud:atualizarStatus", (
    hunger,
    thirst
) => {
    setStatus("hunger", hunger);
    setStatus("thirst", thirst);
});

