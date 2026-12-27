var integration = {}

integration._android = function () {
    return (typeof Android !== 'undefined') ? Android : null;
}

integration.showBanner = function (){
    if(!integration.ads){
        try{
            var bridge = integration._android();
            if (bridge) bridge.showAndroidBanner();
        }catch(e){
            console.log(e)
        }
    }else{
        console.log("App is Pro")
    }
}

integration.hideBanner = function (){
	try{
		var bridge = integration._android();
		if (bridge) bridge.hideAndroidBanner();
	}catch(e){
		console.log(e)
	}
}

integration.showInterstitial = function (){
    if(!integration.ads){
        try{
            var bridge = integration._android();
            if (bridge) bridge.showAd();
        }catch(e){
            console.log(e)
        }
    }else{
        console.log("App is Pro")
    }
}

integration.showRewardedAd = function(){
    if(!integration.ads){
        try{
            var bridge = integration._android();
            if (bridge) bridge.showRewardedAd();
        }catch(e){
            console.log(e)
        }
    }else{
        console.log("App is Pro")
    }
}

integration.rewarded = function(){
    document.getElementById("currentrewards").innerHTML = "Got ad Reward!"
}

integration.landscape = function (){
	try{
		var bridge = integration._android();
		if (bridge) bridge.landscape();
	}catch(e){
		console.log(e)
	}
}

integration.portrait = function (){
	try{
		var bridge = integration._android();
		if (bridge) bridge.portrait();
	}catch(e){
		console.log(e)
	}
}

integration.alert = function(txt){
    try{
        var bridge = integration._android();
        if (bridge) bridge.showAlert(txt);
    }catch(e){
        console.log(e)
    }
}

integration.rateThisApp = function(){
    try{
        var bridge = integration._android();
        if (bridge) bridge.rateThisApp();
    }catch(e){
        console.log(e)
    }
}

integration.shareText = function(txt, title){
    try{
        var bridge = integration._android();
        if (bridge) bridge.shareText(txt, title);
    }catch(e){
        console.log(e)
    }
}

integration.shareThisApp = function(txt, title){
    try{
        var bridge = integration._android();
        if (bridge) bridge.shareThisApp(txt, title);
    }catch(e){
        console.log(e)
    }
}

integration.removeAds = function(){
    try{
        var bridge = integration._android();
        if (bridge) bridge.removeAds();
    }catch(e){
        console.log(e)
    }
}

integration.ads = false
integration.itsads = function(n){
    if(n == 1){
        integration.hideBanner()
        integration.ads = true
    }else{
        integration.ads = false
    }
}
