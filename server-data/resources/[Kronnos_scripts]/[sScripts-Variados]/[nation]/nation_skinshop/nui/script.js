const resourceName = GetParentResourceName();
var clothes = {};
var myClothes = {};
var currentSection = "";
var currentComponent = 0;
var currentTexture = 0;
var gender = "male";
var activeCam = 1;
var activePage = 0;
var pageTracking = [];
var inMenu = false;
var changingSlide = false;
var changingCam = false;
var componentCams = {};
var componentHovered = "default";


const cams = [
    "body", "head", "chest", "legs", "feet"
];

const getCamIndex = (cam) => {
    for (let i in cams) 
        if (cams[i] == cam) return i;
    return 0;
}

const components = [
    "tops", "undershirts", "legs", "accessories", "torsos", "hats", "glasses", "shoes", 
    "bags", "ears", "decals", "bodyArmors", "masks", "bracelets", "watches"
];


const turnPage = (bool, comp) => {
    slide(bool);
    hoverElement($("."+components[comp])[0])
}

const componentsMapping = {
    default: { right: "tops", down: "tops", up: "tops", left: "tops" },
    tops: { right: "undershirts", down: "legs" },
    undershirts: { left: "tops", down: "accessories", right: () => { turnPage(true, 8); } },
    legs: { right: "accessories", up: "tops" },
    accessories: { left: "legs", up: "undershirts", down: "torsos", right: () => { turnPage(true, 8); } },
    torsos: { left: "legs", up: "accessories", down: "shoes", right: "hats" },
    hats: { left: "torsos", up: "accessories", down: "shoes", right: "glasses" },
    glasses: { left: "hats", up: "accessories", down: "shoes", right: () => { turnPage(true, 12); } },
    shoes: { left: "legs", up: "torsos", right: () => { turnPage(true, 12); } },
    bags: { left: () => { turnPage(false, 1);}, down: "masks", right: "ears", },
    ears: { left: "bags", down: "bodyArmors", right: "decals", },
    decals: { left: "ears", down: "bodyArmors", right: () => { slide(true); } },
    masks: { up: "bags", right: "bodyArmors", left: () => { turnPage(false, 7); } },
    bodyArmors: { up: "ears", right: () => { slide(true);}, left: "masks", down: "bracelets" },
    bracelets: { up: "bodyArmors", right: "watches", left: "masks" },
    watches: { up: "bodyArmors", right: () => { slide(true); }, left: "bracelets" },
}


const selectElement = (dir) => {
    let section = componentsMapping[componentHovered];
    if (!section) return;
    let elementSelected = section[dir];
    if (elementSelected) {
        if (typeof(elementSelected) == "function")
            elementSelected();
        else {
            let el = $("."+elementSelected)[0];
            if ($(el).hasClass("component-blocked")) {
                componentHovered = elementSelected;
                selectElement(dir);
            } else
                hoverElement(el);
        }
    }
}

const hoverElement = (el) => {
    if ($(el).hasClass("component-blocked")) return;
    $(".component").removeClass("component-hover");
    $(el).addClass("component-hover");
    let element = el.className.split(" ")[1];
    componentHovered = element;
}

const keys = {
    [8]: "back",
    [13]: "enter",
    [27]: "esc",
    [32]: "space",
    [37]: "left",
    [38]: "up",
    [39]: "right",
    [40]: "down",
    [49]: "slot1",
    [50]: "slot2",
    [51]: "slot3",
    [52]: "slot4",
    [53]: "slot5",
    [65]: "a",
    [68]: "d",
    [88]: "x"
}

const actionKeys = {
    back: () => {
        if ($(".popup").hasClass("popup-active"))
            deny();
        else
            slide(false, false, true);
    },
    esc: () => {
        if ($(".popup").hasClass("popup-active"))
            deny();
        else
            $.post(`https://${resourceName}/close`);
    },
    enter: () => {
        if ($(".popup").hasClass("popup-active"))
            buy();
        else if (activePage != pages.length - 1)
            showSection(componentHovered);
        else
            changeTexture(true);
    },
    space: () => {
        requestPopup();
    },
    left: () => {
        if ($(".popup").hasClass("popup-active")) return;
        if (activePage == pages.length - 1)
            selectCloth(currentSection, currentComponent, -1);
        else 
            selectElement("left");
    },
    up: () => {
        if ($(".popup").hasClass("popup-active")) return;
        if (activePage == pages.length - 1)
            selectCloth(currentSection, currentComponent, -4, -4);
        else
            selectElement("up");
    },
    right: () => {
        if ($(".popup").hasClass("popup-active")) return;
        if (activePage == pages.length - 1) 
            selectCloth(currentSection, currentComponent, 1);
        else 
            selectElement("right");
    },
    down: () => {
        if ($(".popup").hasClass("popup-active")) return;
        if (activePage == pages.length - 1) 
            selectCloth(currentSection, currentComponent, 4, 4);
        else
            selectElement("down");
    },

    a: () => {
        $.post(`https://${resourceName}/rotate`, JSON.stringify({ increase: true }));
    },

    d: () => {
        $.post(`https://${resourceName}/rotate`, JSON.stringify({ increase: false }));
    },

    slot1: () => {
        changeCam(false, 0);
    },

    slot2: () => {
        changeCam(false, 1);
    },

    slot3: () => {
        changeCam(false, 2);
    },

    slot4: () => {
        changeCam(false, 3);
    },

    slot5: () => {
        changeCam(false, 4);
    },

    x: () => {
        $.post(`https://${resourceName}/handsup`, JSON.stringify({}));
    }
}


const componentsHash = {
    ["masks"]: 1,
    ["torsos"]: 3,
    ["legs"]: 4,
    ["bags"]: 5,
    ["shoes"]: 6,
    ["accessories"]: 7,
    ["undershirts"]: 8,
    ["bodyArmors"]: 9,
    ["decals"]: 10,
    ["tops"]: 11,
    ["hats"]: "p0",
    ["glasses"]: "p1",
    ["ears"]: "p2",
    ["watches"]: "p6",
    ["bracelets"]: "p7",
}

const pages = [ "one", "two", "three"];
const pagesHash = {
    one : "01",
    two : "02",
    three : "03"
};


const changeSectionImages = (gender) => {
    for (i in components) {
        let component = components[i];
        let classe = "."+component;
        let element = $(classe);
        element.html("<p>"+lang[components[i]]+"</>")
        element.css("background-image", "url("+imgDir+"/menu/"+gender+"/"+component+".png)").attr("onmouseover", "hoverElement(this)").attr("onclick", "showSection('"+component+"')");
        if (clothes[component] && clothes[component].blocked) {
            let div = `<div class="blocked"><i class="fas fa-lock"></i></div>`;
            element.addClass("component-blocked").append(div).attr("onmouseover", "").attr("onclick", "");
        }
    }
};



const buildCamIcons = () => {
    activeCam = 1;
    updateCamIcon();
}

const updateCamIcon = () => {
    let cam = cams[activeCam];
    let icon = icons[cam];
    $(".cam-icon").html(icon);
}


const startNui = () => {
    let div = `
    <div class="top">
        <div class="title">
            `+lang.title+`
        </div>
        <div class="controls-container">
            <div class="cam">
                <div class="cam-container">
                    <div class="cam-icon"></div>
                </div>
                <div class="arrows">
                    <div class="arrow arrow-left" onclick="changeCam(false)">
                        <i class="fas fa-chevron-left"></i>
                    </div>
                    <div class="arrow arrow-right" onclick="changeCam(true)">
                        <i class="fas fa-chevron-right"></i>
                    </div>
                </div>
            </div>
            <div class="texture">
                <div class="texture-icon">
                    <i class="fas fa-palette"></i>
                </div>
                <div class="arrows">
                    <div class="arrow arrow-left" onclick="changeTexture(false)">
                        <i class="fas fa-chevron-left"></i>
                    </div>
                    <div class="arrow arrow-right" onclick="changeTexture(true)">
                        <i class="fas fa-chevron-right"></i>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="pages-container">
        <div class="middle page-one">
            <div class="component tops"></div>
            <div class="component undershirts"></div>
            <div class="component legs"></div>
            <div class="component accessories"></div>
            <div class="component torsos"></div>
            <div class="component hats"></div>
            <div class="component glasses"></div>
            <div class="component shoes"></div>
        </div>
        <div class="middle page-two">
            <div class="page-two-left">
                <div class="component bags"></div>
                <div class="component masks"></div>
            </div>
            <div class="page-two-right">
                <div class="page-two-right-top">
                    <div class="component ears"></div>
                    <div class="component decals"></div>
                </div>
                <div class="page-two-right-bottom">
                    <div class="component bodyArmors"></div>
                    <div class="component bracelets"></div>
                    <div class="component watches"></div>
                </div>
            </div>
        </div>
        <div class="middle page-three" tabindex="-1"></div>
    </div>

    <div class="bottom">
        <button class="btn cancel" onclick="slide(false, false, true)">
            <svg xmlns="http://www.w3.org/2000/svg" width="7" height="12" viewBox="0 0 7 12" fill="none">
                <path d="M6 11L1 6L6 1" stroke="white" stroke-opacity="0.2" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
            </svg>
            <span>`+lang.back+`</span>
        </button>
        <div class="btn pages">
            <div class="arrows">
                <div class="arrow arrow-left">
                    <i class="fas fa-chevron-left" onclick="slide(false)"></i>
                </div>
                <div class="arrow arrow-right" onclick="slide(true)">
                    <i class="fas fa-chevron-right"></i>
                </div>
            </div>
            <div class="page"></div>
        </div>
        <button class="btn value" onclick="requestPopup()">
            <p id="value">`+lang.priceText(0)+`</p>
        </button>
    </div>

    <div class="rotate">
        <svg xmlns="http://www.w3.org/2000/svg" width="15" height="9" viewBox="0 0 15 9" fill="none">
            <path d="M5.71777 5.71777L7.07037 7.07037L5.71777 8.42296" stroke="white" stroke-opacity="0.25" stroke-width="0.614815" stroke-linecap="round" stroke-linejoin="round"/>
            <path d="M9.77552 6.78896C12.1641 6.26717 13.8333 5.07546 13.8333 3.68885C13.8333 1.82133 10.8054 0.307373 7.07034 0.307373C3.33525 0.307373 0.307373 1.82133 0.307373 3.68885C0.307373 5.55638 3.33525 7.07034 7.07034 7.07034" stroke="white" stroke-opacity="0.25" stroke-width="0.614815" stroke-linecap="round" stroke-linejoin="round"/>
        </svg>
        <p>Pressione A e D para girar seu personagem</p>
    </div>

    <div class="popup-container">
        <div class="popup">
            <div class="popup-header">
                <i class="fas fa-exclamation-circle"></i>
                <p>`+lang.confirm+`</p>
            </div>
            <div class="popup-text"></div>
            <div class="popup-buttons">
                <button class="btn pay" onclick="buy()"><span>`+lang.yes+`</span></button>
                <button class="btn deny" onclick="deny()"><span>`+lang.no+`</span></button>
            </div>
            <div class="popup-loading">
                <div class="lds-ring"><div></div><div></div><div></div><div></div></div>
                <i class="far fa-check-circle success"></i>
                <i class="fas fa-ban fail"></i>
            </div>
        </div>
    </div>`
    ;

    let container = $(".container");
    let deco = $(".deco");
    const actions = {
        show: (data) => {
            clothes = data.clothes;
            myClothes = data.myClothes;
            componentCams = data.componentCams;
            gender = myClothes.gender;
            pageTracking = [];
            container.addClass("tilt-in-fwd-tr").removeClass("swing-out-top-bck").html(div).show();
            deco.show();
            changeSectionImages(gender);
            buildCamIcons();
            inMenu = true;
            slide(false, 0);
            changeCam(false, 0);
        },

        hide: (data) => {
            if (!inMenu) return; 
            container.addClass("swing-out-top-bck").removeClass("tilt-in-fwd-tr");
            pageTracking = [];
            inMenu = false;
            deco.hide();
            setTimeout(() => {
                container.hide();
            }, 450)
        },


        updateTotal: (data) => {
            $("#value").fadeOut(400, function() {
                $(this).text(lang.priceText(data.total)).fadeIn(400);
            });
        },
    }

    window.addEventListener("message", (event) => {
        let action = event.data.action;
        if (actions[action]) actions[action](event.data);
    });

    document.onkeydown = (data) => {
        if (!inMenu || changingSlide) return;
        let key = keys[data.which];
        if (actionKeys[key]) actionKeys[key]();
    };
}




$(() => {
    var loaded = false;
    window.addEventListener("message", function (event) {
		let message = event.data.message;
		if (message === "authenticated " && !loaded) {
            loaded = true;
            startNui();
            $.post(`https://${resourceName}/loaded`);
        }
	});
})

const getClothVariance = (clothSection, index, variance) => {
    let count = 0;
    if (variance > 0) {
        for (let i = index+1; i < clothSection.drawables; i++) {
            if (i < 0 || !clothSection[i].blocked) count++;
            if (count == variance) return i;
        }
    } else {
        for (let i = index-1; i >= -1; i--) {
            if (i < 0 || !clothSection[i].blocked) count--;
            if (count == variance) return i;
        }
    }
    return -1;
}

const selectCloth = (section, index, variance) => {
    if (!clothes[currentSection] || changingSlide || clothes[currentSection].drawables < index+variance) return;
    let indexToGo = index+variance;
    if (variance != 0)
        indexToGo = getClothVariance(clothes[currentSection], index, variance);
    $.post(`https://${resourceName}/selectCloth`, JSON.stringify({ key: section, component: indexToGo }), (data) => {
        myClothes = data.myClothes;
        currentComponent = myClothes[section][0];
        currentTexture = myClothes[section][1];
        if (clothes[currentSection][currentComponent] && clothes[currentSection][currentComponent][currentTexture].blocked) 
            changeTexture(true);
        else (activePage == pages.length-1 && !changingSlide)
            $("#"+currentSection+"-"+currentComponent).focus();
    });
}

const changeTexture = (increase) => {
    if(!clothes[currentSection] || !clothes[currentSection][currentComponent] || changingSlide) return;
    let max = clothes[currentSection][currentComponent].textures;
    if (increase) 
        if (currentTexture+1 < max) currentTexture++; else currentTexture = 0;
    else
        if (currentTexture-1 >= 0) currentTexture--; else currentTexture = max-1;

    if(clothes[currentSection][currentComponent][currentTexture].blocked) {
        changeTexture(increase);
        return;
    }
    $.post(`https://${resourceName}/selectCloth`, JSON.stringify({ key: currentSection, component: currentComponent, texture: currentTexture }), (data) => {
        myClothes = data.myClothes;
        currentTexture = myClothes[currentSection][1];
        if (activePage == pages.length-1 && !changingSlide)
            $("#"+currentSection+"-"+currentComponent).focus();
    })
}

const imageError = (el, section) => {
    let element = $(el.parentElement);
    let img = icons[section];
    element.html(img);
}

const showSection = (section) => {
    if(!clothes[section] || clothes[section].blocked) return;
    currentSection = section;
    let container = $(".page-three").html("");
    for (let i = -1; i < clothes[section].drawables; i++) {
        if (i >= 0 && clothes[section][i].blocked) continue;
        let k = i;
        let price = "";
        let indexPrice = `<div class="item-index">`+k+`</div><div class="item-price">`+price+`</div>`;
        let img = `<img src="`+imgDir+`clothes/`+gender+`/`+componentsHash[section]+`/`+i+`.png" onerror="imageError(this, '`+section+`')">`;
        if (k < 0) { 
            k = lang.default; 
            img = icons[section]; 
            indexPrice = `<div class="item-index">`+k+`</div>`;
        }  
        else {
            price = lang.priceText(clothes[section][i].price || 0);
            indexPrice = `<div class="item-index">`+k+`</div><div class="item-price">`+price+`</div>`;
        }
        container.append(`
        <div class="item" tabindex="-1" id="`+section+`-`+i+`" onclick="selectCloth('`+section+`', `+i+`, 0)">
            <div class="item-img">`+img+`</div>`+indexPrice+`
        </div>
        `);
        /* container.append(`
        <div class="item" tabindex="-1" id="`+section+`-`+i+`" onclick="selectCloth('`+section+`', `+i+`, 0)">
            <div class="item-img" style="background-image: url(`+imgDir+`clothes/`+gender+`/`+componentsHash[section]+`/`+i+`.png);">`+img+`</div>`+indexPrice+`
        </div>
        `); */
    }
    
    container.get(0).scrollTo({top: 0, behavior: 'smooth'});
    let index = myClothes[section][0];
    let texture = myClothes[section][1];
    currentComponent = index;
    currentTexture = texture;
    setTimeout(() => {
        if (activePage == pages.length-1 && !changingSlide)
            $("#"+section+"-"+index).focus();
    }, 1000);
    slide(false, pages.length-1);
    changeCam(false, getCamIndex(componentCams[section]));

}

const slide = (increase, forcePage, back) => {
    if ((increase && activePage+1 == pages.length-1 && !clothes[currentSection]) || changingSlide) 
        return;
    if (forcePage !== false && forcePage !== undefined) {
        pageTracking.push(activePage);
        activePage = forcePage;
    }
    else if (back && pageTracking.length > 0) {
        activePage = pageTracking.pop();
        changeCam(false, 0);
    }
    else {
        pageTracking.push(activePage);
        if (increase && activePage+1 < pages.length-1)
            activePage++;
        else if (!increase && activePage-1 >= 0) 
            activePage--;
        else {
            pageTracking.pop();
            return;
        }
    }
    changingSlide = true;
    $('div').blur();
    $(".component").removeClass("component-hover");
    if (activePage == 0) 
        componentHovered = "default";
    else if (activePage == 1) 
        componentHovered = components[8];
    let page = pages[activePage];
    let el = $(".page-"+page);
    for (let i in pages)
        $(".middle").removeClass("page-"+pages[i]+"-active");
    el.addClass("page-"+page+"-active");
    $(".page").text(pagesHash[page]);
    setTimeout(()=>{
        changingSlide = false;
    }, 650)
}



const changeCam = (increase, force) => {
    if (changingCam || (force != undefined && force == activeCam)) return;
    changingCam = true;
    if (force != undefined) 
        activeCam = force;
    else if (increase)  
        if (activeCam+1 < cams.length)
            activeCam++;
        else
            activeCam = 0;
    else 
        if (activeCam-1 >= 0) 
            activeCam--;
        else 
            activeCam = cams.length-1;
    
    updateCamIcon();
    $.post(`https://${resourceName}/changeCam`, JSON.stringify({ cam: cams[activeCam] }));
    setTimeout(()=>{
        changingCam = false;
    }, 300);
}


const buy = () => {
    $(".popup-loading").addClass("popup-loading-active")
    $(".lds-ring").fadeIn(300);
    $.post(`https://${resourceName}/buy`, JSON.stringify({}), (data)=>{
        let classe = ".fail";
        if (data) classe = ".success";
        $(".lds-ring").fadeOut(300, ()=>{
            $(classe).addClass("icon-active");
            setTimeout(() =>{
                deny();
            },2000)
        });
    });
}

const deny = () => {
    $(".popup").removeClass("popup-active");
    $(".popup-container").fadeOut(500, ()=>{
        $(".popup-loading").removeClass("popup-loading-active")
        $(".lds-ring").hide();
        $(".popup-loading i").removeClass("icon-active");
    });
}

const requestPopup = () => {
    $.post(`https://${resourceName}/requestPopup`, JSON.stringify({}), (data)=>{
        if (data.message) {
            $(".popup-text").html("<p>"+data.message+"</p>");
            $(".popup-container").fadeIn(500, ()=>{
                $(".popup").addClass("popup-active");
            });
        }
    });
}

