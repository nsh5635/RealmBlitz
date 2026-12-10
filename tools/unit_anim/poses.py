"""FLUX.2 Klein 편집으로 동작 핵심 자세(키프레임)를 뽑는 ComfyUI 워크플로 만들기.
참고한 애니메이션 원칙 (웹 조사):
 - 걷기: 접지(contact) → 지나감(passing, 몸이 가장 높음) → 반대발 접지 → 지나감, 머리 위아래 흔들림
 - 근접 공격: 예비동작(anticipation) → 내려치기(+잔상 smear 1장) → 따라가기(follow-through, 오래 멈춤) → 돌아오기(recovery)
 - 원거리: 당기기 → 쏘기 → 돌아오기 / 프레임 시간은 예비·따라가기를 길게, 내려치기는 짧게
"""
import json, sys
SUF = ", identical design, colors and equipment as the reference, same chibi pixel art style, thick dark navy outline, side view facing right, full body, plain light gray background"
WALK = {
 "w1": "walking, big stride: right leg forward, left leg back",
 "w2": "walking, passing pose: left knee lifted high, right leg straight under the body",
 "w3": "walking, big stride: left leg forward, right leg back",
 "w4": "walking, passing pose: right knee lifted high, left leg straight under the body",
}
MELEE = lambda w: {
 "a1": f"anticipation pose: leaning back and lifting the {w} high behind his head, ready to strike",
 "a2": f"striking pose: swinging the {w} down and forward in a big arc, body lunging forward, front knee bent",
 "a3": f"follow-through pose: {w} fully extended low in front after the hit, body leaning forward",
}
P = {
 "Knight": dict(walk=WALK, atk=MELEE("sword")),
 "Swordsman": dict(walk=WALK, atk=MELEE("greatsword")),
 "Berserker": dict(walk=WALK, atk=MELEE("battle axe")),
 "King": dict(walk=WALK, atk=MELEE("golden scepter")),
 "Lancer": dict(walk=WALK, atk={
   "a1": "anticipation pose: pulling the long spear back close to the body, crouching, ready to thrust",
   "a2": "thrusting pose: stabbing the long spear straight forward with arms fully extended, big lunge step forward",
   "a3": "follow-through pose: spear still extended forward, body leaning forward"}),
 "Horseman": dict(walk={
   "w1": "galloping pose: the horse with all four legs gathered under its body",
   "w2": "galloping pose: the horse with front legs reaching forward and hind legs pushing back, stretched out",
   "w3": "galloping pose: the horse landing on its front legs, hind legs coming forward",
   "w4": "galloping pose: the horse pushing off with hind legs, front legs lifted"}, atk={
   "a1": "the rider lifting the lance up and back, horse rearing slightly",
   "a2": "the rider thrusting the lance straight forward, horse lunging forward",
   "a3": "the rider holding the lance forward after the hit, horse standing"}),
 "Archer": dict(walk=WALK, atk={
   "a1": "drawing the bow: arrow nocked, pulling the bowstring back to the cheek, aiming forward",
   "a2": "releasing: bowstring snapped forward, arrow just left the bow, bow arm extended forward",
   "a3": "recovering: lowering the bow slightly, reaching for a new arrow"}),
 "Mage": dict(walk=WALK, atk={
   "a1": "casting anticipation: raising the crystal staff high above, the crystal glowing",
   "a2": "casting: thrusting the crystal staff forward toward the right, bright blue glow at the crystal tip",
   "a3": "after casting: staff lowered in front, small sparkles fading"}),
 "Special1": dict(walk=WALK, atk={
   "a1": "gathering light: holding the glowing orb close to the chest with both hands, eyes closed",
   "a2": "healing: raising both hands up high, the golden orb shining brightly above the head",
   "a3": "after healing: arms lowering, soft golden glow fading"}),
 "Special2": dict(walk={
   "w1": "the catapult rolling to the right, wheels turning",
   "w2": "the catapult rolling to the right, slightly bumped up",
   "w3": "the catapult rolling to the right, wheels turning",
   "w4": "the catapult rolling to the right, slightly bumped up"}, atk={
   "a1": "the throwing arm pulled fully back and down, loaded with the stone, ropes tight",
   "a2": "the throwing arm swung fully forward and up, the stone launching away to the right",
   "a3": "the throwing arm resting upright after the launch, empty"}),
}

EQUIP = {
 "Knight": "holding his steel sword in the front hand and the blue kite shield on the back arm",
 "Swordsman": "holding his big greatsword in the front hand and the checkered shield on the back arm",
 "Berserker": "holding his big battle axe",
 "King": "holding his golden scepter and the blue fleur-de-lis shield, wearing his crown and red cape",
 "Lancer": "holding his long spear and the round blue shield",
 "Horseman": "the knight riding the brown horse, holding the striped lance",
 "Archer": "holding his wooden longbow, quiver of arrows on his back",
 "Mage": "holding his wooden staff with the blue crystal, wearing the starry blue hat",
 "Special1": "holding the small glowing golden orb",
 "Special2": "the wooden catapult with blue wheels and two blue banners",
}

def workflow(uid, seed=6000):
    wf = {"1": {"class_type": "UNETLoader", "inputs": {"unet_name": "flux-2-klein-4b-fp8.safetensors", "weight_dtype": "default"}},
          "2": {"class_type": "CLIPLoader", "inputs": {"clip_name": "qwen_3_4b.safetensors", "type": "flux2"}},
          "3": {"class_type": "VAELoader", "inputs": {"vae_name": "flux2-vae.safetensors"}},
          "4": {"class_type": "LoadImage", "inputs": {"image": f"ref_{uid}.png"}},
          "5": {"class_type": "VAEEncode", "inputs": {"pixels": ["4", 0], "vae": ["3", 0]}},
          "9": {"class_type": "EmptyFlux2LatentImage", "inputs": {"width": 768, "height": 768, "batch_size": 3}}}
    poses = {**P[uid]["walk"], **P[uid]["atk"]}
    rows = []
    for k, (name, txt) in enumerate(poses.items()):
        b = 100 + k * 10
        noun = "catapult" if uid == "Special2" else ("rider on horse" if uid == "Horseman" else "character")
        wf[str(b)] = {"class_type": "CLIPTextEncode", "inputs": {"clip": ["2", 0], "text": f"Same pixel art {noun} as the reference, {EQUIP[uid]}, {txt}{SUF}"}}
        wf[str(b+1)] = {"class_type": "ReferenceLatent", "inputs": {"conditioning": [str(b), 0], "latent": ["5", 0]}}
        wf[str(b+2)] = {"class_type": "ConditioningZeroOut", "inputs": {"conditioning": [str(b), 0]}}
        wf[str(b+3)] = {"class_type": "KSampler", "inputs": {"model": ["1", 0], "positive": [str(b+1), 0], "negative": [str(b+2), 0], "latent_image": ["9", 0], "seed": seed + k * 7, "steps": 4, "cfg": 1, "sampler_name": "euler", "scheduler": "simple", "denoise": 1}}
        wf[str(b+4)] = {"class_type": "VAEDecode", "inputs": {"samples": [str(b+3), 0], "vae": ["3", 0]}}
        # 3장을 384로 줄여 가로로 이어 붙인 한 줄 (검토·자르기용 격자)
        wf[str(b+5)] = {"class_type": "ImageScale", "inputs": {"image": [str(b+4), 0], "upscale_method": "lanczos", "width": 384, "height": 384, "crop": "disabled"}}
        for j in range(3):
            wf[f"{b}{j}x"] = {"class_type": "ImageFromBatch", "inputs": {"image": [str(b+5), 0], "batch_index": j, "length": 1}}
        wf[f"{b}r1"] = {"class_type": "ImageStitch", "inputs": {"image1": [f"{b}0x", 0], "image2": [f"{b}1x", 0], "direction": "right", "match_image_size": False, "spacing_width": 0, "spacing_color": "white"}}
        wf[f"{b}r"] = {"class_type": "ImageStitch", "inputs": {"image1": [f"{b}r1", 0], "image2": [f"{b}2x", 0], "direction": "right", "match_image_size": False, "spacing_width": 0, "spacing_color": "white"}}
        rows.append(f"{b}r")
    cur = rows[0]
    for k, r in enumerate(rows[1:]):
        wf[f"g{k}"] = {"class_type": "ImageStitch", "inputs": {"image1": [cur, 0], "image2": [r, 0], "direction": "down", "match_image_size": False, "spacing_width": 0, "spacing_color": "white"}}
        cur = f"g{k}"
    wf["save"] = {"class_type": "SaveImage", "inputs": {"images": [cur, 0], "filename_prefix": f"art_anim2/grid_{uid}"}}
    return wf

if __name__ == "__main__":
    print(json.dumps(workflow(sys.argv[1]), ensure_ascii=False, separators=(",", ":")))
