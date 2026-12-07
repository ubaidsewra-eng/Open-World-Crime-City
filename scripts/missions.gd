extends Node
class_name CityMissionManager

signal mission_updated(title: String, progress: String)
signal reward_earned(amount: int)
signal progress_changed(index: int, is_complete: bool)
signal dialogue_changed(speaker: String, line: String, visible: bool, line_number: int, line_total: int)
signal objective_progress_changed(text: String)
signal attempt_count_changed(attempts: int)
signal campaign_stats_changed(stats: Dictionary)

const CAMPAIGN_LENGTH := 120
const CHAPTERS := [
	"THE FIRST SPARK", "DOCKSIDE DEBTS", "NORTHSIDE PRESSURE",
	"THE INDUSTRIAL WAR", "AIRPORT NIGHTFALL", "THE WATERFRONT JOBS",
	"STADIUM SHADOWS", "UNIVERSITY CONNECTION", "THE CITY UNDER FIRE",
	"THE LAST EMPIRE"
]
const MISSION_NAMES := [
	"An Unwelcome Introduction", "A Favour With Interest", "The Long Way Home",
	"Loose Ends", "No Witnesses", "A Dangerous Delivery",
	"Old Friends, New Problems", "The Missing Ledger", "A Quiet Extraction",
	"Pressure Point", "The Last Safe Route", "A New Arrangement"
]
const MISSION_TYPES := ["ENTER_CAR", "DRIVE_DISTANCE", "DRIVE_TO", "ESCAPE_POLICE", "ON_FOOT", "COLLECT_CASH"]
const HEIST_CAMPAIGN_INDICES := [18, 54, 102]
const HEIST_MISSIONS := [
	{"name":"The Dockside Ledger","chapter":"DOCKSIDE DEBTS","target":Vector3(440,0,-440),"escape":Vector3(560,0,-300),"reward":5200,"brief":"A ledger inside the dockside records office can expose Hale's payment network. Choose an approach, reach the office on foot, secure the ledger and escape."},
	{"name":"The False Exit","chapter":"THE INDUSTRIAL WAR","target":Vector3(760,0,-260),"escape":Vector3(920,0,-80),"reward":6800,"brief":"A contractor is moving evidence before dawn. Break into the depot, recover the transfer drive and reach the extraction point."},
	{"name":"Hale's Emergency Vault","chapter":"THE CITY UNDER FIRE","target":Vector3(1050,0,1110),"escape":Vector3(1180,0,1180),"reward":9000,"brief":"Hale has moved his emergency accounts into a fortified city vault. Recover the account book and escape before his network can close the route."}
]
const CHAPTER_BRIEFINGS := [
	[
		{"speaker":"MAYA","line":"The northside freight crews are using the same hidden dispatch channel. Find the person coordinating their routes."},
		{"speaker":"PLAYER","line":"I'll trace the shipments back to whoever is giving the orders."}
	],
	[
		{"speaker":"MAYA","line":"Hale's contractors have started moving their records. We need proof before the files disappear."},
		{"speaker":"PLAYER","line":"I'll get the records and find out who is protecting him."}
	],
	[
		{"speaker":"MAYA","line":"The airport is becoming the centre of this operation. Every shipment points to a larger network."},
		{"speaker":"PLAYER","line":"Then I'll follow the manifests until we reach the people behind it."}
	],
	[
		{"speaker":"MAYA","line":"The waterfront crews are fighting over the same accounts. Use the conflict to find a way inside."},
		{"speaker":"PLAYER","line":"I'll keep the factions busy while we secure the evidence."}
	],
	[
		{"speaker":"MAYA","line":"Someone is using the stadium events to move money unnoticed. Watch the service entrances."},
		{"speaker":"PLAYER","line":"I'll follow the money, not the crowd."}
	],
	[
		{"speaker":"MAYA","line":"The university connection looks legitimate on paper. The payments say otherwise."},
		{"speaker":"PLAYER","line":"I'll find the person signing off on those transfers."}
	],
	[
		{"speaker":"MAYA","line":"The city is under pressure, and Hale is using the confusion to erase his trail."},
		{"speaker":"PLAYER","line":"We have come too far to let him disappear now."}
	],
	[
		{"speaker":"MAYA","line":"The last pieces point to Hale's inner circle. This is where the loose ends finally meet."},
		{"speaker":"PLAYER","line":"Let's finish the investigation and bring the whole operation down."}
	]
]
const OPENING_DIALOGUE := [
	[
		{"speaker":"MAYA","line":"Ubaid, that meeting was a setup. The street is about to get crowded."},
		{"speaker":"PLAYER","line":"Then I'm not staying here. My car is nearby."},
		{"speaker":"MAYA","line":"Take it and get to the safehouse. I'll contact you there."}
	],
	[
		{"speaker":"MAYA","line":"You made it. Someone searched the safehouse while you were away."},
		{"speaker":"PLAYER","line":"What were they looking for?"},
		{"speaker":"MAYA","line":"A message was left at the bank. Go on foot and keep your eyes open."}
	],
	[
		{"speaker":"COURIER","line":"I was told to hand this over only in person."},
		{"speaker":"PLAYER","line":"Who sent you?"},
		{"speaker":"COURIER","line":"A name is all I have: Dockside. Don't let the police find that note."}
	],
	[
		{"speaker":"MAYA","line":"The note points to an unpaid debt near the docks."},
		{"speaker":"PLAYER","line":"We need cash before they come looking."},
		{"speaker":"MAYA","line":"Collect what you can around the city. Then we deal with the tail."}
	],
	[
		{"speaker":"DISPATCH","line":"Units are moving in. Suspect is wanted in connection with the Dockside incident."},
		{"speaker":"PLAYER","line":"They've picked the wrong day."},
		{"speaker":"MAYA","line":"Lose them, then meet me when the streets are clear."}
	],
	[
		{"speaker":"MAYA","line":"A driver up north has information about the people behind the setup."},
		{"speaker":"PLAYER","line":"I'll get there. What am I looking for?"},
		{"speaker":"MAYA","line":"A blue warehouse beside the north route. Don't leave until you have answers."}
	],
	[
		{"speaker":"MAYA","line":"The driver gave us a name: Victor Hale. He controls the old freight yard."},
		{"speaker":"PLAYER","line":"Then I'll find the yard and see what he left behind."},
		{"speaker":"MAYA","line":"Go to the freight office. Keep your car close; this could turn ugly."}
	],
	[
		{"speaker":"PLAYER","line":"The office is empty. Someone moved the records."},
		{"speaker":"MAYA","line":"A dockworker saw a courier heading for the waterfront on foot."},
		{"speaker":"PLAYER","line":"I'll search the waterfront. No sirens this time."}
	],
	[
		{"speaker":"COURIER","line":"You are late. Hale's people are watching every road."},
		{"speaker":"PLAYER","line":"Give me the ledger and get out of here."},
		{"speaker":"COURIER","line":"Take it. The ledger lists a drop at the old exchange."}
	],
	[
		{"speaker":"MAYA","line":"They know you have the ledger. Police scanners are lighting up."},
		{"speaker":"PLAYER","line":"I'll draw them away from the exchange."},
		{"speaker":"MAYA","line":"Lose the pursuit, then return to the city."}
	],
	[
		{"speaker":"MAYA","line":"The ledger points to a cash stash near the market."},
		{"speaker":"PLAYER","line":"I'll recover it. That should buy us time."},
		{"speaker":"MAYA","line":"Do it quickly. Hale is moving his crew tonight."}
	],
	[
		{"speaker":"MAYA","line":"We have enough to identify Hale's next move."},
		{"speaker":"PLAYER","line":"Where is he heading?"},
		{"speaker":"MAYA","line":"The northern overlook. Get there before his convoy leaves."}
	],
	[
		{"speaker":"MAYA","line":"Hale's convoy is carrying more than cash. We need proof of who funds him."},
		{"speaker":"PLAYER","line":"Where do I start?"},
		{"speaker":"MAYA","line":"The airport freight terminal. Find the shipment manifest and stay alert."}
	],
	[
		{"speaker":"PLAYER","line":"The manifest names a private security contractor."},
		{"speaker":"MAYA","line":"Their field office is across the industrial district. Get there before they move the files."},
		{"speaker":"PLAYER","line":"I'll take the main road and make it quick."}
	],
	[
		{"speaker":"MAYA","line":"The office records show payments routed through a storage depot."},
		{"speaker":"PLAYER","line":"Then the depot is our next stop."},
		{"speaker":"MAYA","line":"Go on foot for the final approach. Cameras cover the vehicle entrance."}
	],
	[
		{"speaker":"PLAYER","line":"I found the transfer schedule. Hale is moving the money tonight."},
		{"speaker":"MAYA","line":"The schedule points to a safe route through the eastern highway."},
		{"speaker":"PLAYER","line":"I'll get ahead of the convoy."}
	],
	[
		{"speaker":"DISPATCH","line":"All units, be advised: a high-priority suspect is moving through the eastern corridor."},
		{"speaker":"PLAYER","line":"They are trying to box me in."},
		{"speaker":"MAYA","line":"Break away from the pursuit. We still need you for the final lead."}
	],
	[
		{"speaker":"MAYA","line":"The convoy's route is exposed, but Hale has bought protection across the city."},
		{"speaker":"PLAYER","line":"How do we hit back?"},
		{"speaker":"MAYA","line":"Recover the emergency funds from the old market. Then we can expose the whole network."}
	],
	[
		{"speaker":"MAYA","line":"The dockside accounts are the key to the next stage. Your lead is DOCKSIDE Midnight Evidence."},
		{"speaker":"PLAYER","line":"I'll get into the car and move now."},
		{"speaker":"MAYA","line":"The route is marked. Get moving before their security team arrives."}
	],
	[
		{"speaker":"MAYA","line":"The dockside accounts is the key to the next stage. Your lead is DOCKSIDE False Safehouse."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"MAYA","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"MAYA","line":"The dockside accounts is the key to the next stage. Your lead is DOCKSIDE Vanishing Manifest."},
		{"speaker":"PLAYER","line":"I'll leave the car outside and approach carefully."},
		{"speaker":"MAYA","line":"The foreman has one page of the ledger. Get it before the night shift changes."}
	],
	[
		{"speaker":"MAYA","line":"The dockside accounts is the key to the next stage. Your lead is DOCKSIDE Crimson Exchange."},
		{"speaker":"PLAYER","line":"I'll take the vehicle and reach the rendezvous."},
		{"speaker":"MAYA","line":"Stay on the route until the contact confirms the handoff."}
	],
	[
		{"speaker":"MAYA","line":"The dockside accounts is the key to the next stage. Your lead is DOCKSIDE Final Contract."},
		{"speaker":"PLAYER","line":"I'll draw the units away, then lose the pursuit."},
		{"speaker":"MAYA","line":"Do not return until the wanted level is clear. We need you for what comes next."}
	],
	[
		{"speaker":"MAYA","line":"The dockside accounts is the key to the next stage. Your lead is DOCKSIDE Shadow Convoy."},
		{"speaker":"PLAYER","line":"I'll recover the cash and fund the next contact."},
		{"speaker":"MAYA","line":"Bring back the money. Every payment helps us trace the people above Hale."}
	],
	[
		{"speaker":"MAYA","line":"The northern freight route is the key to the next stage. Your lead is NORTHSIDE Broken Witness."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"MAYA","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"MAYA","line":"The northern freight route is the key to the next stage. Your lead is NORTHSIDE Silent Route."},
		{"speaker":"PLAYER","line":"I'll leave the car outside and approach carefully."},
		{"speaker":"MAYA","line":"A mechanic has the registration list. Reach the workshop and bring it back."}
	],
	[
		{"speaker":"MAYA","line":"The northern freight route is the key to the next stage. Your lead is NORTHSIDE Hidden Signal."},
		{"speaker":"PLAYER","line":"I'll take the vehicle and reach the rendezvous."},
		{"speaker":"MAYA","line":"Stay on the route until the contact confirms the handoff."}
	],
	[
		{"speaker":"MAYA","line":"The northern freight route is the key to the next stage. Your lead is NORTHSIDE Last Account."},
		{"speaker":"PLAYER","line":"I'll draw the units away, then lose the pursuit."},
		{"speaker":"MAYA","line":"Do not return until the wanted level is clear. We need you for what comes next."}
	],
	[
		{"speaker":"MAYA","line":"The northern freight route is the key to the next stage. Your lead is NORTHSIDE Cold Shipment."},
		{"speaker":"PLAYER","line":"I'll recover the cash and fund the next contact."},
		{"speaker":"MAYA","line":"Bring back the money. Every payment helps us trace the people above Hale."}
	],
	[
		{"speaker":"MAYA","line":"The northern freight route is the key to the next stage. Your lead is NORTHSIDE Burning Contact."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"MAYA","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"MAYA","line":"The northern freight route is the key to the next stage. Your lead is NORTHSIDE Midnight Evidence."},
		{"speaker":"PLAYER","line":"I'll get into the car and move now."},
		{"speaker":"MAYA","line":"The route is marked. Get moving before their security team arrives."}
	],
	[
		{"speaker":"MAYA","line":"The northern freight route is the key to the next stage. Your lead is NORTHSIDE False Safehouse."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"MAYA","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"MAYA","line":"The northern freight route is the key to the next stage. Your lead is NORTHSIDE Vanishing Manifest."},
		{"speaker":"PLAYER","line":"I'll leave the car outside and approach carefully."},
		{"speaker":"MAYA","line":"A mechanic has the registration list. Reach the workshop and bring it back."}
	],
	[
		{"speaker":"MAYA","line":"The northern freight route is the key to the next stage. Your lead is NORTHSIDE Crimson Exchange."},
		{"speaker":"PLAYER","line":"I'll take the vehicle and reach the rendezvous."},
		{"speaker":"MAYA","line":"Stay on the route until the contact confirms the handoff."}
	],
	[
		{"speaker":"MAYA","line":"The northern freight route is the key to the next stage. Your lead is NORTHSIDE Final Contract."},
		{"speaker":"PLAYER","line":"I'll draw the units away, then lose the pursuit."},
		{"speaker":"MAYA","line":"Do not return until the wanted level is clear. We need you for what comes next."}
	],
	[
		{"speaker":"MAYA","line":"The northern freight route is the key to the next stage. Your lead is NORTHSIDE Shadow Convoy."},
		{"speaker":"PLAYER","line":"I'll recover the cash and fund the next contact."},
		{"speaker":"MAYA","line":"Bring back the money. Every payment helps us trace the people above Hale."}
	],
	[
		{"speaker":"MAYA","line":"The industrial security network is the key to the next stage. Your lead is INDUSTRIAL Broken Witness."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"MAYA","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"MAYA","line":"The industrial security network is the key to the next stage. Your lead is INDUSTRIAL Silent Route."},
		{"speaker":"PLAYER","line":"I'll leave the car outside and approach carefully."},
		{"speaker":"MAYA","line":"A former guard will talk if you reach the marked location without drawing attention."}
	],
	[
		{"speaker":"MAYA","line":"The industrial security network is the key to the next stage. Your lead is INDUSTRIAL Hidden Signal."},
		{"speaker":"PLAYER","line":"I'll take the vehicle and reach the rendezvous."},
		{"speaker":"MAYA","line":"Stay on the route until the contact confirms the handoff."}
	],
	[
		{"speaker":"MAYA","line":"The industrial security network is the key to the next stage. Your lead is INDUSTRIAL Last Account."},
		{"speaker":"PLAYER","line":"I'll draw the units away, then lose the pursuit."},
		{"speaker":"MAYA","line":"Do not return until the wanted level is clear. We need you for what comes next."}
	],
	[
		{"speaker":"MAYA","line":"The industrial security network is the key to the next stage. Your lead is INDUSTRIAL Cold Shipment."},
		{"speaker":"PLAYER","line":"I'll recover the cash and fund the next contact."},
		{"speaker":"MAYA","line":"Bring back the money. Every payment helps us trace the people above Hale."}
	],
	[
		{"speaker":"MAYA","line":"The industrial security network is the key to the next stage. Your lead is INDUSTRIAL Burning Contact."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"MAYA","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"MAYA","line":"The industrial security network is the key to the next stage. Your lead is INDUSTRIAL Midnight Evidence."},
		{"speaker":"PLAYER","line":"I'll get into the car and move now."},
		{"speaker":"MAYA","line":"The route is marked. Get moving before their security team arrives."}
	],
	[
		{"speaker":"MAYA","line":"The industrial security network is the key to the next stage. Your lead is INDUSTRIAL False Safehouse."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"MAYA","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"MAYA","line":"The industrial security network is the key to the next stage. Your lead is INDUSTRIAL Vanishing Manifest."},
		{"speaker":"PLAYER","line":"I'll leave the car outside and approach carefully."},
		{"speaker":"MAYA","line":"A former guard will talk if you reach the marked location without drawing attention."}
	],
	[
		{"speaker":"MAYA","line":"The industrial security network is the key to the next stage. Your lead is INDUSTRIAL Crimson Exchange."},
		{"speaker":"PLAYER","line":"I'll take the vehicle and reach the rendezvous."},
		{"speaker":"MAYA","line":"Stay on the route until the contact confirms the handoff."}
	],
	[
		{"speaker":"MAYA","line":"The industrial security network is the key to the next stage. Your lead is INDUSTRIAL Final Contract."},
		{"speaker":"PLAYER","line":"I'll draw the units away, then lose the pursuit."},
		{"speaker":"MAYA","line":"Do not return until the wanted level is clear. We need you for what comes next."}
	],
	[
		{"speaker":"MAYA","line":"The industrial security network is the key to the next stage. Your lead is INDUSTRIAL Shadow Convoy."},
		{"speaker":"PLAYER","line":"I'll recover the cash and fund the next contact."},
		{"speaker":"MAYA","line":"Bring back the money. Every payment helps us trace the people above Hale."}
	],
	[
		{"speaker":"MAYA","line":"The airport cargo operation is the key to the next stage. Your lead is AIRPORT Broken Witness."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"MAYA","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"MAYA","line":"The airport cargo operation is the key to the next stage. Your lead is AIRPORT Silent Route."},
		{"speaker":"PLAYER","line":"I'll leave the car outside and approach carefully."},
		{"speaker":"MAYA","line":"A ground handler has the missing cargo numbers. Find the handler before the shift ends."}
	],
	[
		{"speaker":"MAYA","line":"The airport cargo operation is the key to the next stage. Your lead is AIRPORT Hidden Signal."},
		{"speaker":"PLAYER","line":"I'll take the vehicle and reach the rendezvous."},
		{"speaker":"MAYA","line":"Stay on the route until the contact confirms the handoff."}
	],
	[
		{"speaker":"MAYA","line":"The airport cargo operation is the key to the next stage. Your lead is AIRPORT Last Account."},
		{"speaker":"PLAYER","line":"I'll draw the units away, then lose the pursuit."},
		{"speaker":"MAYA","line":"Do not return until the wanted level is clear. We need you for what comes next."}
	],
	[
		{"speaker":"MAYA","line":"The airport cargo operation is the key to the next stage. Your lead is AIRPORT Cold Shipment."},
		{"speaker":"PLAYER","line":"I'll recover the cash and fund the next contact."},
		{"speaker":"MAYA","line":"Bring back the money. Every payment helps us trace the people above Hale."}
	],
	[
		{"speaker":"MAYA","line":"The airport cargo operation is the key to the next stage. Your lead is AIRPORT Burning Contact."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"MAYA","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"MAYA","line":"The airport cargo operation is the key to the next stage. Your lead is AIRPORT Midnight Evidence."},
		{"speaker":"PLAYER","line":"I'll get into the car and move now."},
		{"speaker":"MAYA","line":"The route is marked. Get moving before their security team arrives."}
	],
	[
		{"speaker":"MAYA","line":"The airport cargo operation is the key to the next stage. Your lead is AIRPORT False Safehouse."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"MAYA","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"MAYA","line":"The airport cargo operation is the key to the next stage. Your lead is AIRPORT Vanishing Manifest."},
		{"speaker":"PLAYER","line":"I'll leave the car outside and approach carefully."},
		{"speaker":"MAYA","line":"A ground handler has the missing cargo numbers. Find the handler before the shift ends."}
	],
	[
		{"speaker":"MAYA","line":"The airport cargo operation is the key to the next stage. Your lead is AIRPORT Crimson Exchange."},
		{"speaker":"PLAYER","line":"I'll take the vehicle and reach the rendezvous."},
		{"speaker":"MAYA","line":"Stay on the route until the contact confirms the handoff."}
	],
	[
		{"speaker":"MAYA","line":"The airport cargo operation is the key to the next stage. Your lead is AIRPORT Final Contract."},
		{"speaker":"PLAYER","line":"I'll draw the units away, then lose the pursuit."},
		{"speaker":"MAYA","line":"Do not return until the wanted level is clear. We need you for what comes next."}
	],
	[
		{"speaker":"MAYA","line":"The airport cargo operation is the key to the next stage. Your lead is AIRPORT Shadow Convoy."},
		{"speaker":"PLAYER","line":"I'll recover the cash and fund the next contact."},
		{"speaker":"MAYA","line":"Bring back the money. Every payment helps us trace the people above Hale."}
	],
	[
		{"speaker":"MAYA","line":"The waterfront transfer chain is the key to the next stage. Your lead is WATERFRONT Broken Witness."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"MAYA","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"MAYA","line":"The waterfront transfer chain is the key to the next stage. Your lead is WATERFRONT Silent Route."},
		{"speaker":"PLAYER","line":"I'll leave the car outside and approach carefully."},
		{"speaker":"MAYA","line":"The contact is waiting near the service road. Keep your vehicle out of sight."}
	],
	[
		{"speaker":"MAYA","line":"The waterfront transfer chain is the key to the next stage. Your lead is WATERFRONT Hidden Signal."},
		{"speaker":"PLAYER","line":"I'll take the vehicle and reach the rendezvous."},
		{"speaker":"MAYA","line":"Stay on the route until the contact confirms the handoff."}
	],
	[
		{"speaker":"MAYA","line":"The waterfront transfer chain is the key to the next stage. Your lead is WATERFRONT Last Account."},
		{"speaker":"PLAYER","line":"I'll draw the units away, then lose the pursuit."},
		{"speaker":"MAYA","line":"Do not return until the wanted level is clear. We need you for what comes next."}
	],
	[
		{"speaker":"MAYA","line":"The waterfront transfer chain is the key to the next stage. Your lead is WATERFRONT Cold Shipment."},
		{"speaker":"PLAYER","line":"I'll recover the cash and fund the next contact."},
		{"speaker":"MAYA","line":"Bring back the money. Every payment helps us trace the people above Hale."}
	],
	[
		{"speaker":"MAYA","line":"The waterfront transfer chain is the key to the next stage. Your lead is WATERFRONT Burning Contact."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"MAYA","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"MAYA","line":"The waterfront transfer chain is the key to the next stage. Your lead is WATERFRONT Midnight Evidence."},
		{"speaker":"PLAYER","line":"I'll get into the car and move now."},
		{"speaker":"MAYA","line":"The route is marked. Get moving before their security team arrives."}
	],
	[
		{"speaker":"MAYA","line":"The waterfront transfer chain is the key to the next stage. Your lead is WATERFRONT False Safehouse."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"MAYA","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"MAYA","line":"The waterfront transfer chain is the key to the next stage. Your lead is WATERFRONT Vanishing Manifest."},
		{"speaker":"PLAYER","line":"I'll leave the car outside and approach carefully."},
		{"speaker":"MAYA","line":"The contact is waiting near the service road. Keep your vehicle out of sight."}
	],
	[
		{"speaker":"MAYA","line":"The waterfront transfer chain is the key to the next stage. Your lead is WATERFRONT Crimson Exchange."},
		{"speaker":"PLAYER","line":"I'll take the vehicle and reach the rendezvous."},
		{"speaker":"MAYA","line":"Stay on the route until the contact confirms the handoff."}
	],
	[
		{"speaker":"MAYA","line":"The waterfront transfer chain is the key to the next stage. Your lead is WATERFRONT Final Contract."},
		{"speaker":"PLAYER","line":"I'll draw the units away, then lose the pursuit."},
		{"speaker":"MAYA","line":"Do not return until the wanted level is clear. We need you for what comes next."}
	],
	[
		{"speaker":"MAYA","line":"The waterfront transfer chain is the key to the next stage. Your lead is WATERFRONT Shadow Convoy."},
		{"speaker":"PLAYER","line":"I'll recover the cash and fund the next contact."},
		{"speaker":"MAYA","line":"Bring back the money. Every payment helps us trace the people above Hale."}
	],
	[
		{"speaker":"RAFI","line":"The stadium security contract is the key to the next stage. Your lead is STADIUM Broken Witness."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"RAFI","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"RAFI","line":"The stadium security contract is the key to the next stage. Your lead is STADIUM Silent Route."},
		{"speaker":"PLAYER","line":"I'll leave the car outside and approach carefully."},
		{"speaker":"RAFI","line":"A night technician copied the access schedule. Meet him and secure the copy."}
	],
	[
		{"speaker":"RAFI","line":"The stadium security contract is the key to the next stage. Your lead is STADIUM Hidden Signal."},
		{"speaker":"PLAYER","line":"I'll take the vehicle and reach the rendezvous."},
		{"speaker":"RAFI","line":"Stay on the route until the contact confirms the handoff."}
	],
	[
		{"speaker":"RAFI","line":"The stadium security contract is the key to the next stage. Your lead is STADIUM Last Account."},
		{"speaker":"PLAYER","line":"I'll draw the units away, then lose the pursuit."},
		{"speaker":"RAFI","line":"Do not return until the wanted level is clear. We need you for what comes next."}
	],
	[
		{"speaker":"RAFI","line":"The stadium security contract is the key to the next stage. Your lead is STADIUM Cold Shipment."},
		{"speaker":"PLAYER","line":"I'll recover the cash and fund the next contact."},
		{"speaker":"RAFI","line":"Bring back the money. Every payment helps us trace the people above Hale."}
	],
	[
		{"speaker":"RAFI","line":"The stadium security contract is the key to the next stage. Your lead is STADIUM Burning Contact."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"RAFI","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"RAFI","line":"The stadium security contract is the key to the next stage. Your lead is STADIUM Midnight Evidence."},
		{"speaker":"PLAYER","line":"I'll get into the car and move now."},
		{"speaker":"RAFI","line":"The route is marked. Get moving before their security team arrives."}
	],
	[
		{"speaker":"RAFI","line":"The stadium security contract is the key to the next stage. Your lead is STADIUM False Safehouse."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"RAFI","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"RAFI","line":"The stadium security contract is the key to the next stage. Your lead is STADIUM Vanishing Manifest."},
		{"speaker":"PLAYER","line":"I'll leave the car outside and approach carefully."},
		{"speaker":"RAFI","line":"A night technician copied the access schedule. Meet him and secure the copy."}
	],
	[
		{"speaker":"RAFI","line":"The stadium security contract is the key to the next stage. Your lead is STADIUM Crimson Exchange."},
		{"speaker":"PLAYER","line":"I'll take the vehicle and reach the rendezvous."},
		{"speaker":"RAFI","line":"Stay on the route until the contact confirms the handoff."}
	],
	[
		{"speaker":"RAFI","line":"The stadium security contract is the key to the next stage. Your lead is STADIUM Final Contract."},
		{"speaker":"PLAYER","line":"I'll draw the units away, then lose the pursuit."},
		{"speaker":"RAFI","line":"Do not return until the wanted level is clear. We need you for what comes next."}
	],
	[
		{"speaker":"RAFI","line":"The stadium security contract is the key to the next stage. Your lead is STADIUM Shadow Convoy."},
		{"speaker":"PLAYER","line":"I'll recover the cash and fund the next contact."},
		{"speaker":"RAFI","line":"Bring back the money. Every payment helps us trace the people above Hale."}
	],
	[
		{"speaker":"DR. SEN","line":"The university data pipeline is the key to the next stage. Your lead is CAMPUS Broken Witness."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"DR. SEN","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"DR. SEN","line":"The university data pipeline is the key to the next stage. Your lead is CAMPUS Silent Route."},
		{"speaker":"PLAYER","line":"I'll leave the car outside and approach carefully."},
		{"speaker":"DR. SEN","line":"The research assistant has the access key. Reach the campus meeting point and retrieve it."}
	],
	[
		{"speaker":"DR. SEN","line":"The university data pipeline is the key to the next stage. Your lead is CAMPUS Hidden Signal."},
		{"speaker":"PLAYER","line":"I'll take the vehicle and reach the rendezvous."},
		{"speaker":"DR. SEN","line":"Stay on the route until the contact confirms the handoff."}
	],
	[
		{"speaker":"DR. SEN","line":"The university data pipeline is the key to the next stage. Your lead is CAMPUS Last Account."},
		{"speaker":"PLAYER","line":"I'll draw the units away, then lose the pursuit."},
		{"speaker":"DR. SEN","line":"Do not return until the wanted level is clear. We need you for what comes next."}
	],
	[
		{"speaker":"DR. SEN","line":"The university data pipeline is the key to the next stage. Your lead is CAMPUS Cold Shipment."},
		{"speaker":"PLAYER","line":"I'll recover the cash and fund the next contact."},
		{"speaker":"DR. SEN","line":"Bring back the money. Every payment helps us trace the people above Hale."}
	],
	[
		{"speaker":"DR. SEN","line":"The university data pipeline is the key to the next stage. Your lead is CAMPUS Burning Contact."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"DR. SEN","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"DR. SEN","line":"The university data pipeline is the key to the next stage. Your lead is CAMPUS Midnight Evidence."},
		{"speaker":"PLAYER","line":"I'll get into the car and move now."},
		{"speaker":"DR. SEN","line":"The route is marked. Get moving before their security team arrives."}
	],
	[
		{"speaker":"DR. SEN","line":"The university data pipeline is the key to the next stage. Your lead is CAMPUS False Safehouse."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"DR. SEN","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"DR. SEN","line":"The university data pipeline is the key to the next stage. Your lead is CAMPUS Vanishing Manifest."},
		{"speaker":"PLAYER","line":"I'll leave the car outside and approach carefully."},
		{"speaker":"DR. SEN","line":"The research assistant has the access key. Reach the campus meeting point and retrieve it."}
	],
	[
		{"speaker":"DR. SEN","line":"The university data pipeline is the key to the next stage. Your lead is CAMPUS Crimson Exchange."},
		{"speaker":"PLAYER","line":"I'll take the vehicle and reach the rendezvous."},
		{"speaker":"DR. SEN","line":"Stay on the route until the contact confirms the handoff."}
	],
	[
		{"speaker":"DR. SEN","line":"The university data pipeline is the key to the next stage. Your lead is CAMPUS Final Contract."},
		{"speaker":"PLAYER","line":"I'll draw the units away, then lose the pursuit."},
		{"speaker":"DR. SEN","line":"Do not return until the wanted level is clear. We need you for what comes next."}
	],
	[
		{"speaker":"DR. SEN","line":"The university data pipeline is the key to the next stage. Your lead is CAMPUS Shadow Convoy."},
		{"speaker":"PLAYER","line":"I'll recover the cash and fund the next contact."},
		{"speaker":"DR. SEN","line":"Bring back the money. Every payment helps us trace the people above Hale."}
	],
	[
		{"speaker":"MAYA","line":"The city's emergency contracts are the key to the next stage. Your lead is CIVIC Broken Witness."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"MAYA","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"MAYA","line":"The city's emergency contracts is the key to the next stage. Your lead is CIVIC Silent Route."},
		{"speaker":"PLAYER","line":"I'll leave the car outside and approach carefully."},
		{"speaker":"MAYA","line":"A city clerk has the original invoices. We need the complete set before they vanish."}
	],
	[
		{"speaker":"MAYA","line":"The city's emergency contracts is the key to the next stage. Your lead is CIVIC Hidden Signal."},
		{"speaker":"PLAYER","line":"I'll take the vehicle and reach the rendezvous."},
		{"speaker":"MAYA","line":"Stay on the route until the contact confirms the handoff."}
	],
	[
		{"speaker":"MAYA","line":"The city's emergency contracts is the key to the next stage. Your lead is CIVIC Last Account."},
		{"speaker":"PLAYER","line":"I'll draw the units away, then lose the pursuit."},
		{"speaker":"MAYA","line":"Do not return until the wanted level is clear. We need you for what comes next."}
	],
	[
		{"speaker":"MAYA","line":"The city's emergency contracts is the key to the next stage. Your lead is CIVIC Cold Shipment."},
		{"speaker":"PLAYER","line":"I'll recover the cash and fund the next contact."},
		{"speaker":"MAYA","line":"Bring back the money. Every payment helps us trace the people above Hale."}
	],
	[
		{"speaker":"MAYA","line":"The city's emergency contracts is the key to the next stage. Your lead is CIVIC Burning Contact."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"MAYA","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"MAYA","line":"The city's emergency contracts is the key to the next stage. Your lead is CIVIC Midnight Evidence."},
		{"speaker":"PLAYER","line":"I'll get into the car and move now."},
		{"speaker":"MAYA","line":"The route is marked. Get moving before their security team arrives."}
	],
	[
		{"speaker":"MAYA","line":"The city's emergency contracts is the key to the next stage. Your lead is CIVIC False Safehouse."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"MAYA","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"MAYA","line":"The city's emergency contracts is the key to the next stage. Your lead is CIVIC Vanishing Manifest."},
		{"speaker":"PLAYER","line":"I'll leave the car outside and approach carefully."},
		{"speaker":"MAYA","line":"A city clerk has the original invoices. We need the complete set before they vanish."}
	],
	[
		{"speaker":"MAYA","line":"The city's emergency contracts is the key to the next stage. Your lead is CIVIC Crimson Exchange."},
		{"speaker":"PLAYER","line":"I'll take the vehicle and reach the rendezvous."},
		{"speaker":"MAYA","line":"Stay on the route until the contact confirms the handoff."}
	],
	[
		{"speaker":"MAYA","line":"The city's emergency contracts is the key to the next stage. Your lead is CIVIC Final Contract."},
		{"speaker":"PLAYER","line":"I'll draw the units away, then lose the pursuit."},
		{"speaker":"MAYA","line":"Do not return until the wanted level is clear. We need you for what comes next."}
	],
	[
		{"speaker":"MAYA","line":"The city's emergency contracts is the key to the next stage. Your lead is CIVIC Shadow Convoy."},
		{"speaker":"PLAYER","line":"I'll recover the cash and fund the next contact."},
		{"speaker":"MAYA","line":"Bring back the money. Every payment helps us trace the people above Hale."}
	],
	[
		{"speaker":"MAYA","line":"Hale's inner circle is the key to the next stage. Your lead is EMPIRE Broken Witness."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"MAYA","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"MAYA","line":"Hale's inner circle is the key to the next stage. Your lead is EMPIRE Silent Route."},
		{"speaker":"PLAYER","line":"I'll leave the car outside and approach carefully."},
		{"speaker":"MAYA","line":"An informant has agreed to meet. Secure the final lead and bring the operation to a close."}
	],
	[
		{"speaker":"MAYA","line":"Hale's inner circle is the key to the next stage. Your lead is EMPIRE Hidden Signal."},
		{"speaker":"PLAYER","line":"I'll take the vehicle and reach the rendezvous."},
		{"speaker":"MAYA","line":"Stay on the route until the contact confirms the handoff."}
	],
	[
		{"speaker":"MAYA","line":"Hale's inner circle is the key to the next stage. Your lead is EMPIRE Last Account."},
		{"speaker":"PLAYER","line":"I'll draw the units away, then lose the pursuit."},
		{"speaker":"MAYA","line":"Do not return until the wanted level is clear. We need you for what comes next."}
	],
	[
		{"speaker":"MAYA","line":"Hale's inner circle is the key to the next stage. Your lead is EMPIRE Cold Shipment."},
		{"speaker":"PLAYER","line":"I'll recover the cash and fund the next contact."},
		{"speaker":"MAYA","line":"Bring back the money. Every payment helps us trace the people above Hale."}
	],
	[
		{"speaker":"MAYA","line":"Hale's inner circle is the key to the next stage. Your lead is EMPIRE Burning Contact."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"MAYA","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"MAYA","line":"Hale's inner circle is the key to the next stage. Your lead is EMPIRE Midnight Evidence."},
		{"speaker":"PLAYER","line":"I'll get into the car and move now."},
		{"speaker":"MAYA","line":"The route is marked. Get moving before their security team arrives."}
	],
	[
		{"speaker":"MAYA","line":"Hale's inner circle is the key to the next stage. Your lead is EMPIRE False Safehouse."},
		{"speaker":"PLAYER","line":"I'll drive there and secure the evidence."},
		{"speaker":"MAYA","line":"Keep your phone on. The next instruction will depend on what you find."}
	],
	[
		{"speaker":"MAYA","line":"Hale's inner circle is the key to the next stage. Your lead is EMPIRE Vanishing Manifest."},
		{"speaker":"PLAYER","line":"I'll leave the car outside and approach carefully."},
		{"speaker":"MAYA","line":"An informant has agreed to meet. Secure the final lead and bring the operation to a close."}
	],
	[
		{"speaker":"MAYA","line":"Hale's inner circle is the key to the next stage. Your lead is EMPIRE Crimson Exchange."},
		{"speaker":"PLAYER","line":"I'll take the vehicle and reach the rendezvous."},
		{"speaker":"MAYA","line":"Stay on the route until the contact confirms the handoff."}
	],
	[
		{"speaker":"MAYA","line":"Hale's inner circle is the key to the next stage. Your lead is EMPIRE Final Contract."},
		{"speaker":"PLAYER","line":"I'll draw the units away, then lose the pursuit."},
		{"speaker":"MAYA","line":"Do not return until the wanted level is clear. We need you for what comes next."}
	],
	[
		{"speaker":"MAYA","line":"Hale's inner circle is the key to the next stage. Your lead is EMPIRE Shadow Convoy."},
		{"speaker":"PLAYER","line":"I'll recover the cash and fund the next contact."},
		{"speaker":"MAYA","line":"Bring back the money. Every payment helps us trace the people above Hale."}
	]
]
const AUTHORED_OPENING_MISSIONS := [
	{"chapter":"THE FIRST SPARK","name":"A Ride Out of Trouble","type":"ENTER_CAR","target":Vector3(0,0,40),"brief":"A tense meeting goes wrong. Reach your red car and get moving before the street fills with trouble.","progress":"Reach your red car and enter the driver's seat","reward":450},
	{"chapter":"THE FIRST SPARK","name":"The Safehouse Signal","type":"DRIVE_TO","target":Vector3(-40,0,40),"brief":"Your contact has gone quiet. Drive to the safehouse and find out what happened.","progress":"Drive to the safehouse marker","reward":600},
	{"chapter":"THE FIRST SPARK","name":"A Message on Foot","type":"ON_FOOT","target":Vector3(40,0,40),"brief":"A courier left something at the bank. Leave your vehicle and reach the meeting point on foot.","progress":"Leave your car and reach the bank meeting point on foot","reward":650},
	{"chapter":"DOCKSIDE DEBTS","name":"Cash on the Pavement","type":"COLLECT_CASH","target":Vector3(80,0,-80),"brief":"You need a little cash to settle an urgent debt. Collect cash around the city before returning to business.","progress":"Collect $100 in cash pickups","reward":700},
	{"chapter":"DOCKSIDE DEBTS","name":"Lose the Tail","type":"ESCAPE_POLICE","target":Vector3(180,0,-220),"brief":"The deal attracts police attention. Trigger a pursuit, then break line of sight and escape.","progress":"Trigger a police pursuit, then escape and clear your wanted level","reward":900},
	{"chapter":"NORTHSIDE PRESSURE","name":"The Long Run North","type":"DRIVE_DISTANCE","target":Vector3(0,0,-560),"brief":"A trusted driver needs you across town. Cover the distance in your car and reach the northside route.","progress":"Drive 250 metres in your car","reward":850},
	{"chapter":"NORTHSIDE PRESSURE","name":"The Freight Office","type":"DRIVE_TO","target":Vector3(-360,0,-520),"brief":"The driver identified Victor Hale. Reach the old freight office and search for his records.","progress":"Drive to the freight office marker","reward":1050},
	{"chapter":"THE INDUSTRIAL WAR","name":"Footsteps at the Waterfront","type":"ON_FOOT","target":Vector3(520,0,360),"brief":"A dockworker spotted a courier near the waterfront. Park nearby and approach on foot.","progress":"Exit your vehicle and reach the waterfront marker on foot","reward":1150},
	{"chapter":"THE INDUSTRIAL WAR","name":"The Missing Ledger","type":"DRIVE_TO","target":Vector3(680,0,240),"brief":"The courier has the ledger that connects Hale to the freight operation. Reach the old exchange.","progress":"Drive to the old exchange marker","reward":1250},
	{"chapter":"THE INDUSTRIAL WAR","name":"Break the Tail","type":"ESCAPE_POLICE","target":Vector3(180,0,-220),"brief":"Hale's crew reported the ledger theft. Trigger the pursuit and escape before returning to Maya.","progress":"Trigger a police pursuit, then clear your wanted level","reward":1450},
	{"chapter":"AIRPORT NIGHTFALL","name":"Market Recovery","type":"COLLECT_CASH","target":Vector3(-120,0,120),"brief":"Recover the cash stash mentioned in the ledger. Collect enough money to fund the next move.","progress":"Collect $100 in cash pickups","reward":1350},
	{"chapter":"AIRPORT NIGHTFALL","name":"The Northern Overlook","type":"DRIVE_DISTANCE","target":Vector3(0,0,-1120),"brief":"Maya has identified Hale's next move. Drive north and reach the overlook before the convoy leaves.","progress":"Drive at least 250 metres and reach the northern overlook","reward":1650},
	{"chapter":"AIRPORT NIGHTFALL","name":"Manifest of Shadows","type":"DRIVE_TO","target":Vector3(980,0,-620),"brief":"A shipment manifest could expose the people funding Hale. Reach the airport freight terminal and secure the lead.","progress":"Drive to the airport freight terminal","reward":1850},
	{"chapter":"THE WATERFRONT JOBS","name":"The Contractor's Office","type":"DRIVE_TO","target":Vector3(760,0,-260),"brief":"The manifest identifies a private security contractor. Reach its industrial office before the records disappear.","progress":"Drive to the contractor office marker","reward":1950},
	{"chapter":"THE WATERFRONT JOBS","name":"Quiet Entry","type":"ON_FOOT","target":Vector3(920,0,180),"brief":"A storage depot holds the transfer schedule. Park outside and approach the depot on foot.","progress":"Exit your vehicle and reach the depot marker on foot","reward":2100},
	{"chapter":"THE WATERFRONT JOBS","name":"The Eastern Route","type":"DRIVE_DISTANCE","target":Vector3(1120,0,520),"brief":"The transfer schedule reveals an eastern highway route. Cover the distance and reach the corridor before the convoy.","progress":"Drive at least 250 metres and reach the eastern corridor","reward":2250},
	{"chapter":"THE WATERFRONT JOBS","name":"Corridor Lockdown","type":"ESCAPE_POLICE","target":Vector3(180,0,-220),"brief":"A high-priority alert brings police units to the corridor. Trigger the pursuit and escape their search.","progress":"Trigger a police pursuit, then clear your wanted level","reward":2450},
	{"chapter":"THE WATERFRONT JOBS","name":"Emergency Capital","type":"COLLECT_CASH","target":Vector3(-120,0,120),"brief":"Hale's protection network is expensive. Recover the emergency funds and prepare to expose the operation.","progress":"Collect $100 in cash pickups","reward":2600},
	{"chapter":"DOCKSIDE DEBTS","name":"DOCKSIDE Midnight Evidence","type":"ENTER_CAR","target":Vector3(440,0,-440),"brief":"The getaway vehicle is ready near the dockside accounts. Get behind the wheel and move before the security team closes the area.","progress":"Enter the driver's seat of your vehicle","reward":2700},
	{"chapter":"DOCKSIDE DEBTS","name":"DOCKSIDE False Safehouse","type":"DRIVE_TO","target":Vector3(-40,0,680),"brief":"The harbour union is splitting. Find the foreman who can identify Hale's paymasters. Drive to the location, secure the lead and report back to MAYA.","progress":"Drive to the marked meeting point","reward":2815},
	{"chapter":"DOCKSIDE DEBTS","name":"DOCKSIDE Vanishing Manifest","type":"ON_FOOT","target":Vector3(-480,0,-560),"brief":"The foreman has one page of the ledger. Get it before the night shift changes. Leave your vehicle outside the area and approach the meeting point on foot.","progress":"Exit your vehicle and reach the marker on foot","reward":2930},
	{"chapter":"DOCKSIDE DEBTS","name":"DOCKSIDE Crimson Exchange","type":"DRIVE_DISTANCE","target":Vector3(800,0,120),"brief":"A moving contact has information about the dockside accounts. Cover the route in your vehicle and reach the rendezvous.","progress":"Drive at least 250 metres and reach the rendezvous","reward":3045},
	{"chapter":"DOCKSIDE DEBTS","name":"DOCKSIDE Final Contract","type":"ESCAPE_POLICE","target":Vector3(-720,0,480),"brief":"The latest lead has exposed your position. Draw the police away from the dockside accounts and clear your wanted level.","progress":"Trigger a police pursuit, then escape and clear your wanted level","reward":3160},
	{"chapter":"DOCKSIDE DEBTS","name":"DOCKSIDE Shadow Convoy","type":"COLLECT_CASH","target":Vector3(200,0,-920),"brief":"The operation needs fresh funds. Recover $100 in cash pickups to pay the next source and keep the investigation moving.","progress":"Collect $100 in cash pickups","reward":3275},
	{"chapter":"NORTHSIDE PRESSURE","name":"NORTHSIDE Broken Witness","type":"DRIVE_TO","target":Vector3(520,0,880),"brief":"A second freight route runs through the north. Someone is moving vehicles under false registrations. Drive to the location, secure the lead and report back to MAYA.","progress":"Drive to the marked meeting point","reward":3390},
	{"chapter":"NORTHSIDE PRESSURE","name":"NORTHSIDE Silent Route","type":"ON_FOOT","target":Vector3(-240,0,-80),"brief":"A mechanic has the registration list. Reach the workshop and bring it back. Leave your vehicle outside the area and approach the meeting point on foot.","progress":"Exit your vehicle and reach the marker on foot","reward":3505},
	{"chapter":"NORTHSIDE PRESSURE","name":"NORTHSIDE Hidden Signal","type":"DRIVE_DISTANCE","target":Vector3(280,0,-120),"brief":"A moving contact has information about the northern freight route. Cover the route in your vehicle and reach the rendezvous.","progress":"Drive at least 250 metres and reach the rendezvous","reward":3620},
	{"chapter":"NORTHSIDE PRESSURE","name":"NORTHSIDE Last Account","type":"ESCAPE_POLICE","target":Vector3(-160,0,360),"brief":"The latest lead has exposed your position. Draw the police away from the northern freight route and clear your wanted level.","progress":"Trigger a police pursuit, then escape and clear your wanted level","reward":3735},
	{"chapter":"NORTHSIDE PRESSURE","name":"NORTHSIDE Cold Shipment","type":"COLLECT_CASH","target":Vector3(-160,0,-440),"brief":"The operation needs fresh funds. Recover $100 in cash pickups to pay the next source and keep the investigation moving.","progress":"Collect $100 in cash pickups","reward":3850},
	{"chapter":"NORTHSIDE PRESSURE","name":"NORTHSIDE Burning Contact","type":"DRIVE_TO","target":Vector3(480,0,240),"brief":"A second freight route runs through the north. Someone is moving vehicles under false registrations. Drive to the location, secure the lead and report back to MAYA.","progress":"Drive to the marked meeting point","reward":3965},
	{"chapter":"NORTHSIDE PRESSURE","name":"NORTHSIDE Midnight Evidence","type":"ENTER_CAR","target":Vector3(-560,0,160),"brief":"The getaway vehicle is ready near the northern freight route. Get behind the wheel and move before the security team closes the area.","progress":"Enter the driver's seat of your vehicle","reward":4080},
	{"chapter":"NORTHSIDE PRESSURE","name":"NORTHSIDE False Safehouse","type":"DRIVE_TO","target":Vector3(360,0,-560),"brief":"A second freight route runs through the north. Someone is moving vehicles under false registrations. Drive to the location, secure the lead and report back to MAYA.","progress":"Drive to the marked meeting point","reward":4195},
	{"chapter":"NORTHSIDE PRESSURE","name":"NORTHSIDE Vanishing Manifest","type":"ON_FOOT","target":Vector3(120,0,720),"brief":"A mechanic has the registration list. Reach the workshop and bring it back. Leave your vehicle outside the area and approach the meeting point on foot.","progress":"Exit your vehicle and reach the marker on foot","reward":4310},
	{"chapter":"NORTHSIDE PRESSURE","name":"NORTHSIDE Crimson Exchange","type":"DRIVE_DISTANCE","target":Vector3(-640,0,-480),"brief":"A moving contact has information about the northern freight route. Cover the route in your vehicle and reach the rendezvous.","progress":"Drive at least 250 metres and reach the rendezvous","reward":4425},
	{"chapter":"NORTHSIDE PRESSURE","name":"NORTHSIDE Final Contract","type":"ESCAPE_POLICE","target":Vector3(840,0,-80),"brief":"The latest lead has exposed your position. Draw the police away from the northern freight route and clear your wanted level.","progress":"Trigger a police pursuit, then escape and clear your wanted level","reward":4540},
	{"chapter":"NORTHSIDE PRESSURE","name":"NORTHSIDE Shadow Convoy","type":"COLLECT_CASH","target":Vector3(-640,0,680),"brief":"The operation needs fresh funds. Recover $100 in cash pickups to pay the next source and keep the investigation moving.","progress":"Collect $100 in cash pickups","reward":4655},
	{"chapter":"THE INDUSTRIAL WAR","name":"INDUSTRIAL Broken Witness","type":"DRIVE_TO","target":Vector3(0,0,-1000),"brief":"The contractor has moved its records into the industrial district. We need proof linking its officers to Hale. Drive to the location, secure the lead and report back to MAYA.","progress":"Drive to the marked meeting point","reward":4770},
	{"chapter":"THE INDUSTRIAL WAR","name":"INDUSTRIAL Silent Route","type":"ON_FOOT","target":Vector3(160,0,160),"brief":"A former guard will talk if you reach the marked location without drawing attention. Leave your vehicle outside the area and approach the meeting point on foot.","progress":"Exit your vehicle and reach the marker on foot","reward":4885},
	{"chapter":"THE INDUSTRIAL WAR","name":"INDUSTRIAL Hidden Signal","type":"DRIVE_DISTANCE","target":Vector3(-320,0,-40),"brief":"A moving contact has information about the industrial security network. Cover the route in your vehicle and reach the rendezvous.","progress":"Drive at least 250 metres and reach the rendezvous","reward":5000},
	{"chapter":"THE INDUSTRIAL WAR","name":"INDUSTRIAL Last Account","type":"ESCAPE_POLICE","target":Vector3(280,0,-240),"brief":"The latest lead has exposed your position. Draw the police away from the industrial security network and clear your wanted level.","progress":"Trigger a police pursuit, then escape and clear your wanted level","reward":5115},
	{"chapter":"THE INDUSTRIAL WAR","name":"INDUSTRIAL Cold Shipment","type":"COLLECT_CASH","target":Vector3(-80,0,440),"brief":"The operation needs fresh funds. Recover $100 in cash pickups to pay the next source and keep the investigation moving.","progress":"Collect $100 in cash pickups","reward":5230},
	{"chapter":"THE INDUSTRIAL WAR","name":"INDUSTRIAL Burning Contact","type":"DRIVE_TO","target":Vector3(-280,0,-440),"brief":"The contractor has moved its records into the industrial district. We need proof linking its officers to Hale. Drive to the location, secure the lead and report back to MAYA.","progress":"Drive to the marked meeting point","reward":5345},
	{"chapter":"THE INDUSTRIAL WAR","name":"INDUSTRIAL Midnight Evidence","type":"ENTER_CAR","target":Vector3(560,0,160),"brief":"The getaway vehicle is ready near the industrial security network. Get behind the wheel and move before the security team closes the area.","progress":"Enter the driver's seat of your vehicle","reward":5460},
	{"chapter":"THE INDUSTRIAL WAR","name":"INDUSTRIAL False Safehouse","type":"DRIVE_TO","target":Vector3(-560,0,280),"brief":"The contractor has moved its records into the industrial district. We need proof linking its officers to Hale. Drive to the location, secure the lead and report back to MAYA.","progress":"Drive to the marked meeting point","reward":5575},
	{"chapter":"THE INDUSTRIAL WAR","name":"INDUSTRIAL Vanishing Manifest","type":"ON_FOOT","target":Vector3(240,0,-680),"brief":"A former guard will talk if you reach the marked location without drawing attention. Leave your vehicle outside the area and approach the meeting point on foot.","progress":"Exit your vehicle and reach the marker on foot","reward":5690},
	{"chapter":"THE INDUSTRIAL WAR","name":"INDUSTRIAL Crimson Exchange","type":"DRIVE_DISTANCE","target":Vector3(280,0,720),"brief":"A moving contact has information about the industrial security network. Cover the route in your vehicle and reach the rendezvous.","progress":"Drive at least 250 metres and reach the rendezvous","reward":5805},
	{"chapter":"THE INDUSTRIAL WAR","name":"INDUSTRIAL Final Contract","type":"ESCAPE_POLICE","target":Vector3(-760,0,-360),"brief":"The latest lead has exposed your position. Draw the police away from the industrial security network and clear your wanted level.","progress":"Trigger a police pursuit, then escape and clear your wanted level","reward":5920},
	{"chapter":"THE INDUSTRIAL WAR","name":"INDUSTRIAL Shadow Convoy","type":"COLLECT_CASH","target":Vector3(880,0,-280),"brief":"The operation needs fresh funds. Recover $100 in cash pickups to pay the next source and keep the investigation moving.","progress":"Collect $100 in cash pickups","reward":6035},
	{"chapter":"AIRPORT NIGHTFALL","name":"AIRPORT Broken Witness","type":"DRIVE_TO","target":Vector3(-480,0,840),"brief":"The airport manifests show shipments that never reached customs. We need the original cargo trail. Drive to the location, secure the lead and report back to MAYA.","progress":"Drive to the marked meeting point","reward":6150},
	{"chapter":"AIRPORT NIGHTFALL","name":"AIRPORT Silent Route","type":"ON_FOOT","target":Vector3(-40,0,-200),"brief":"A ground handler has the missing cargo numbers. Find the handler before the shift ends. Leave your vehicle outside the area and approach the meeting point on foot.","progress":"Exit your vehicle and reach the marker on foot","reward":6265},
	{"chapter":"AIRPORT NIGHTFALL","name":"AIRPORT Hidden Signal","type":"DRIVE_DISTANCE","target":Vector3(240,0,160),"brief":"A moving contact has information about the airport cargo operation. Cover the route in your vehicle and reach the rendezvous.","progress":"Drive at least 250 metres and reach the rendezvous","reward":6380},
	{"chapter":"AIRPORT NIGHTFALL","name":"AIRPORT Last Account","type":"ESCAPE_POLICE","target":Vector3(-360,0,40),"brief":"The latest lead has exposed your position. Draw the police away from the airport cargo operation and clear your wanted level.","progress":"Trigger a police pursuit, then escape and clear your wanted level","reward":6495},
	{"chapter":"AIRPORT NIGHTFALL","name":"AIRPORT Cold Shipment","type":"COLLECT_CASH","target":Vector3(280,0,-320),"brief":"The operation needs fresh funds. Recover $100 in cash pickups to pay the next source and keep the investigation moving.","progress":"Collect $100 in cash pickups","reward":6610},
	{"chapter":"AIRPORT NIGHTFALL","name":"AIRPORT Burning Contact","type":"DRIVE_TO","target":Vector3(0,0,480),"brief":"The airport manifests show shipments that never reached customs. We need the original cargo trail. Drive to the location, secure the lead and report back to MAYA.","progress":"Drive to the marked meeting point","reward":6725},
	{"chapter":"AIRPORT NIGHTFALL","name":"AIRPORT Midnight Evidence","type":"ENTER_CAR","target":Vector3(-400,0,-400),"brief":"The getaway vehicle is ready near the airport cargo operation. Get behind the wheel and move before the security team closes the area.","progress":"Enter the driver's seat of your vehicle","reward":6840},
	{"chapter":"AIRPORT NIGHTFALL","name":"AIRPORT False Safehouse","type":"DRIVE_TO","target":Vector3(640,0,40),"brief":"The airport manifests show shipments that never reached customs. We need the original cargo trail. Drive to the location, secure the lead and report back to MAYA.","progress":"Drive to the marked meeting point","reward":6955},
	{"chapter":"AIRPORT NIGHTFALL","name":"AIRPORT Vanishing Manifest","type":"ON_FOOT","target":Vector3(-520,0,440),"brief":"A ground handler has the missing cargo numbers. Find the handler before the shift ends. Leave your vehicle outside the area and approach the meeting point on foot.","progress":"Exit your vehicle and reach the marker on foot","reward":7070},
	{"chapter":"AIRPORT NIGHTFALL","name":"AIRPORT Crimson Exchange","type":"DRIVE_DISTANCE","target":Vector3(120,0,-760),"brief":"A moving contact has information about the airport cargo operation. Cover the route in your vehicle and reach the rendezvous.","progress":"Drive at least 250 metres and reach the rendezvous","reward":7185},
	{"chapter":"AIRPORT NIGHTFALL","name":"AIRPORT Final Contract","type":"ESCAPE_POLICE","target":Vector3(480,0,680),"brief":"The latest lead has exposed your position. Draw the police away from the airport cargo operation and clear your wanted level.","progress":"Trigger a police pursuit, then escape and clear your wanted level","reward":7300},
	{"chapter":"AIRPORT NIGHTFALL","name":"AIRPORT Shadow Convoy","type":"COLLECT_CASH","target":Vector3(-880,0,-200),"brief":"The operation needs fresh funds. Recover $100 in cash pickups to pay the next source and keep the investigation moving.","progress":"Collect $100 in cash pickups","reward":7415},
	{"chapter":"THE WATERFRONT JOBS","name":"WATERFRONT Broken Witness","type":"DRIVE_TO","target":Vector3(840,0,-480),"brief":"The waterfront is being used to move money and equipment between crews. The next contact knows the schedule. Drive to the location, secure the lead and report back to MAYA.","progress":"Drive to the marked meeting point","reward":7530},
	{"chapter":"THE WATERFRONT JOBS","name":"WATERFRONT Silent Route","type":"ON_FOOT","target":Vector3(-320,0,960),"brief":"The contact is waiting near the service road. Keep your vehicle out of sight. Leave your vehicle outside the area and approach the meeting point on foot.","progress":"Exit your vehicle and reach the marker on foot","reward":7645},
	{"chapter":"THE WATERFRONT JOBS","name":"WATERFRONT Hidden Signal","type":"DRIVE_DISTANCE","target":Vector3(-120,0,-240),"brief":"A moving contact has information about the waterfront transfer chain. Cover the route in your vehicle and reach the rendezvous.","progress":"Drive at least 250 metres and reach the rendezvous","reward":7760},
	{"chapter":"THE WATERFRONT JOBS","name":"WATERFRONT Last Account","type":"ESCAPE_POLICE","target":Vector3(320,0,120),"brief":"The latest lead has exposed your position. Draw the police away from the waterfront transfer chain and clear your wanted level.","progress":"Trigger a police pursuit, then escape and clear your wanted level","reward":7875},
	{"chapter":"THE WATERFRONT JOBS","name":"WATERFRONT Cold Shipment","type":"COLLECT_CASH","target":Vector3(-400,0,120),"brief":"The operation needs fresh funds. Recover $100 in cash pickups to pay the next source and keep the investigation moving.","progress":"Collect $100 in cash pickups","reward":7990},
	{"chapter":"THE WATERFRONT JOBS","name":"WATERFRONT Burning Contact","type":"DRIVE_TO","target":Vector3(240,0,-400),"brief":"The waterfront is being used to move money and equipment between crews. The next contact knows the schedule. Drive to the location, secure the lead and report back to MAYA.","progress":"Drive to the marked meeting point","reward":8105},
	{"chapter":"THE WATERFRONT JOBS","name":"WATERFRONT Midnight Evidence","type":"ENTER_CAR","target":Vector3(120,0,520),"brief":"The getaway vehicle is ready near the waterfront transfer chain. Get behind the wheel and move before the security team closes the area.","progress":"Enter the driver's seat of your vehicle","reward":8220},
	{"chapter":"THE WATERFRONT JOBS","name":"WATERFRONT False Safehouse","type":"DRIVE_TO","target":Vector3(-520,0,-320),"brief":"The waterfront is being used to move money and equipment between crews. The next contact knows the schedule. Drive to the location, secure the lead and report back to MAYA.","progress":"Drive to the marked meeting point","reward":8335},
	{"chapter":"THE WATERFRONT JOBS","name":"WATERFRONT Vanishing Manifest","type":"ON_FOOT","target":Vector3(680,0,-120),"brief":"The contact is waiting near the service road. Keep your vehicle out of sight. Leave your vehicle outside the area and approach the meeting point on foot.","progress":"Exit your vehicle and reach the marker on foot","reward":8450},
	{"chapter":"THE WATERFRONT JOBS","name":"WATERFRONT Crimson Exchange","type":"DRIVE_DISTANCE","target":Vector3(-440,0,600),"brief":"A moving contact has information about the waterfront transfer chain. Cover the route in your vehicle and reach the rendezvous.","progress":"Drive at least 250 metres and reach the rendezvous","reward":8565},
	{"chapter":"THE WATERFRONT JOBS","name":"WATERFRONT Final Contract","type":"ESCAPE_POLICE","target":Vector3(-80,0,-800),"brief":"The latest lead has exposed your position. Draw the police away from the waterfront transfer chain and clear your wanted level.","progress":"Trigger a police pursuit, then escape and clear your wanted level","reward":8680},
	{"chapter":"THE WATERFRONT JOBS","name":"WATERFRONT Shadow Convoy","type":"COLLECT_CASH","target":Vector3(640,0,600),"brief":"The operation needs fresh funds. Recover $100 in cash pickups to pay the next source and keep the investigation moving.","progress":"Collect $100 in cash pickups","reward":8795},
	{"chapter":"STADIUM SHADOWS","name":"STADIUM Broken Witness","type":"DRIVE_TO","target":Vector3(-960,0,0),"brief":"The stadium contract is a cover for moving restricted equipment through private gates. Drive to the location, secure the lead and report back to RAFI.","progress":"Drive to the marked meeting point","reward":8910},
	{"chapter":"STADIUM SHADOWS","name":"STADIUM Silent Route","type":"ON_FOOT","target":Vector3(760,0,-680),"brief":"A night technician copied the access schedule. Meet him and secure the copy. Leave your vehicle outside the area and approach the meeting point on foot.","progress":"Exit your vehicle and reach the marker on foot","reward":9025},
	{"chapter":"STADIUM SHADOWS","name":"STADIUM Hidden Signal","type":"DRIVE_DISTANCE","target":Vector3(-40,0,240),"brief":"A moving contact has information about the stadium security contract. Cover the route in your vehicle and reach the rendezvous.","progress":"Drive at least 250 metres and reach the rendezvous","reward":9140},
	{"chapter":"STADIUM SHADOWS","name":"STADIUM Last Account","type":"ESCAPE_POLICE","target":Vector3(-200,0,-240),"brief":"The latest lead has exposed your position. Draw the police away from the stadium security contract and clear your wanted level.","progress":"Trigger a police pursuit, then escape and clear your wanted level","reward":9255},
	{"chapter":"STADIUM SHADOWS","name":"STADIUM Cold Shipment","type":"COLLECT_CASH","target":Vector3(400,0,80),"brief":"The operation needs fresh funds. Recover $100 in cash pickups to pay the next source and keep the investigation moving.","progress":"Collect $100 in cash pickups","reward":9370},
	{"chapter":"STADIUM SHADOWS","name":"STADIUM Burning Contact","type":"DRIVE_TO","target":Vector3(-400,0,240),"brief":"The stadium contract is a cover for moving restricted equipment through private gates. Drive to the location, secure the lead and report back to RAFI.","progress":"Drive to the marked meeting point","reward":9485},
	{"chapter":"STADIUM SHADOWS","name":"STADIUM Midnight Evidence","type":"ENTER_CAR","target":Vector3(160,0,-520),"brief":"The getaway vehicle is ready near the stadium security contract. Get behind the wheel and move before the security team closes the area.","progress":"Enter the driver's seat of your vehicle","reward":9600},
	{"chapter":"STADIUM SHADOWS","name":"STADIUM False Safehouse","type":"DRIVE_TO","target":Vector3(280,0,520),"brief":"The stadium contract is a cover for moving restricted equipment through private gates. Drive to the location, secure the lead and report back to RAFI.","progress":"Drive to the marked meeting point","reward":9715},
	{"chapter":"STADIUM SHADOWS","name":"STADIUM Vanishing Manifest","type":"ON_FOOT","target":Vector3(-600,0,-240),"brief":"A night technician copied the access schedule. Meet him and secure the copy. Leave your vehicle outside the area and approach the meeting point on foot.","progress":"Exit your vehicle and reach the marker on foot","reward":9830},
	{"chapter":"STADIUM SHADOWS","name":"STADIUM Crimson Exchange","type":"DRIVE_DISTANCE","target":Vector3(680,0,-280),"brief":"A moving contact has information about the stadium security contract. Cover the route in your vehicle and reach the rendezvous.","progress":"Drive at least 250 metres and reach the rendezvous","reward":9945},
	{"chapter":"STADIUM SHADOWS","name":"STADIUM Final Contract","type":"ESCAPE_POLICE","target":Vector3(-360,0,720),"brief":"The latest lead has exposed your position. Draw the police away from the stadium security contract and clear your wanted level.","progress":"Trigger a police pursuit, then escape and clear your wanted level","reward":10060},
	{"chapter":"STADIUM SHADOWS","name":"STADIUM Shadow Convoy","type":"COLLECT_CASH","target":Vector3(-240,0,-840),"brief":"The operation needs fresh funds. Recover $100 in cash pickups to pay the next source and keep the investigation moving.","progress":"Collect $100 in cash pickups","reward":10175},
	{"chapter":"UNIVERSITY CONNECTION","name":"CAMPUS Broken Witness","type":"DRIVE_TO","target":Vector3(800,0,480),"brief":"The university logs reveal a shell company tied to Hale's security contractor. Drive to the location, secure the lead and report back to DR. SEN.","progress":"Drive to the marked meeting point","reward":10290},
	{"chapter":"UNIVERSITY CONNECTION","name":"CAMPUS Silent Route","type":"ON_FOOT","target":Vector3(-960,0,200),"brief":"The research assistant has the access key. Reach the campus meeting point and retrieve it. Leave your vehicle outside the area and approach the meeting point on foot.","progress":"Exit your vehicle and reach the marker on foot","reward":10405},
	{"chapter":"UNIVERSITY CONNECTION","name":"CAMPUS Hidden Signal","type":"DRIVE_DISTANCE","target":Vector3(160,0,-200),"brief":"A moving contact has information about the university data pipeline. Cover the route in your vehicle and reach the rendezvous.","progress":"Drive at least 250 metres and reach the rendezvous","reward":10520},
	{"chapter":"UNIVERSITY CONNECTION","name":"CAMPUS Last Account","type":"ESCAPE_POLICE","target":Vector3(40,0,320),"brief":"The latest lead has exposed your position. Draw the police away from the university data pipeline and clear your wanted level.","progress":"Trigger a police pursuit, then escape and clear your wanted level","reward":10635},
	{"chapter":"UNIVERSITY CONNECTION","name":"CAMPUS Cold Shipment","type":"COLLECT_CASH","target":Vector3(-280,0,-240),"brief":"The operation needs fresh funds. Recover $100 in cash pickups to pay the next source and keep the investigation moving.","progress":"Collect $100 in cash pickups","reward":10750},
	{"chapter":"UNIVERSITY CONNECTION","name":"CAMPUS Burning Contact","type":"DRIVE_TO","target":Vector3(440,0,0),"brief":"The university logs reveal a shell company tied to Hale's security contractor. Drive to the location, secure the lead and report back to DR. SEN.","progress":"Drive to the marked meeting point","reward":10865},
	{"chapter":"UNIVERSITY CONNECTION","name":"CAMPUS Midnight Evidence","type":"ENTER_CAR","target":Vector3(-360,0,360),"brief":"The getaway vehicle is ready near the university data pipeline. Get behind the wheel and move before the security team closes the area.","progress":"Enter the driver's seat of your vehicle","reward":10980},
	{"chapter":"UNIVERSITY CONNECTION","name":"CAMPUS False Safehouse","type":"DRIVE_TO","target":Vector3(40,0,-560),"brief":"The university logs reveal a shell company tied to Hale's security contractor. Drive to the location, secure the lead and report back to DR. SEN.","progress":"Drive to the marked meeting point","reward":11095},
	{"chapter":"UNIVERSITY CONNECTION","name":"CAMPUS Vanishing Manifest","type":"ON_FOOT","target":Vector3(400,0,480),"brief":"The research assistant has the access key. Reach the campus meeting point and retrieve it. Leave your vehicle outside the area and approach the meeting point on foot.","progress":"Exit your vehicle and reach the marker on foot","reward":11210},
	{"chapter":"UNIVERSITY CONNECTION","name":"CAMPUS Crimson Exchange","type":"DRIVE_DISTANCE","target":Vector3(-720,0,-120),"brief":"A moving contact has information about the university data pipeline. Cover the route in your vehicle and reach the rendezvous.","progress":"Drive at least 250 metres and reach the rendezvous","reward":11325},
	{"chapter":"UNIVERSITY CONNECTION","name":"CAMPUS Final Contract","type":"ESCAPE_POLICE","target":Vector3(640,0,-440),"brief":"The latest lead has exposed your position. Draw the police away from the university data pipeline and clear your wanted level.","progress":"Trigger a police pursuit, then escape and clear your wanted level","reward":11440},
	{"chapter":"UNIVERSITY CONNECTION","name":"CAMPUS Shadow Convoy","type":"COLLECT_CASH","target":Vector3(-200,0,840),"brief":"The operation needs fresh funds. Recover $100 in cash pickups to pay the next source and keep the investigation moving.","progress":"Collect $100 in cash pickups","reward":11555},
	{"chapter":"THE CITY UNDER FIRE","name":"CIVIC Broken Witness","type":"DRIVE_TO","target":Vector3(-440,0,-800),"brief":"Hale is exploiting emergency service contracts to hide payments and redirect public resources. Drive to the location, secure the lead and report back to MAYA.","progress":"Drive to the marked meeting point","reward":11670},
	{"chapter":"THE CITY UNDER FIRE","name":"CIVIC Silent Route","type":"ON_FOOT","target":Vector3(920,0,320),"brief":"A city clerk has the original invoices. We need the complete set before they vanish. Leave your vehicle outside the area and approach the meeting point on foot.","progress":"Exit your vehicle and reach the marker on foot","reward":11785},
	{"chapter":"THE CITY UNDER FIRE","name":"CIVIC Hidden Signal","type":"DRIVE_DISTANCE","target":Vector3(-200,0,80),"brief":"A moving contact has information about the city's emergency contracts. Cover the route in your vehicle and reach the rendezvous.","progress":"Drive at least 250 metres and reach the rendezvous","reward":11900},
	{"chapter":"THE CITY UNDER FIRE","name":"CIVIC Last Account","type":"ESCAPE_POLICE","target":Vector3(120,0,-280),"brief":"The latest lead has exposed your position. Draw the police away from the city's emergency contracts and clear your wanted level.","progress":"Trigger a police pursuit, then escape and clear your wanted level","reward":12015},
	{"chapter":"THE CITY UNDER FIRE","name":"CIVIC Cold Shipment","type":"COLLECT_CASH","target":Vector3(120,0,320),"brief":"The operation needs fresh funds. Recover $100 in cash pickups to pay the next source and keep the investigation moving.","progress":"Collect $100 in cash pickups","reward":12130},
	{"chapter":"THE CITY UNDER FIRE","name":"CIVIC Burning Contact","type":"DRIVE_TO","target":Vector3(-360,0,-200),"brief":"Hale is exploiting emergency service contracts to hide payments and redirect public resources. Drive to the location, secure the lead and report back to MAYA.","progress":"Drive to the marked meeting point","reward":12245},
	{"chapter":"THE CITY UNDER FIRE","name":"CIVIC Midnight Evidence","type":"ENTER_CAR","target":Vector3(480,0,-120),"brief":"The getaway vehicle is ready near the city's emergency contracts. Get behind the wheel and move before the security team closes the area.","progress":"Enter the driver's seat of your vehicle","reward":12360},
	{"chapter":"THE CITY UNDER FIRE","name":"CIVIC False Safehouse","type":"DRIVE_TO","target":Vector3(-320,0,480),"brief":"Hale is exploiting emergency service contracts to hide payments and redirect public resources. Drive to the location, secure the lead and report back to MAYA.","progress":"Drive to the marked meeting point","reward":12475},
	{"chapter":"THE CITY UNDER FIRE","name":"CIVIC Vanishing Manifest","type":"ON_FOOT","target":Vector3(-120,0,-600),"brief":"A city clerk has the original invoices. We need the complete set before they vanish. Leave your vehicle outside the area and approach the meeting point on foot.","progress":"Exit your vehicle and reach the marker on foot","reward":12590},
	{"chapter":"THE CITY UNDER FIRE","name":"CIVIC Crimson Exchange","type":"DRIVE_DISTANCE","target":Vector3(560,0,440),"brief":"A moving contact has information about the city's emergency contracts. Cover the route in your vehicle and reach the rendezvous.","progress":"Drive at least 250 metres and reach the rendezvous","reward":12705},
	{"chapter":"THE CITY UNDER FIRE","name":"CIVIC Final Contract","type":"ESCAPE_POLICE","target":Vector3(-760,0,40),"brief":"The latest lead has exposed your position. Draw the police away from the city's emergency contracts and clear your wanted level.","progress":"Trigger a police pursuit, then escape and clear your wanted level","reward":12820},
	{"chapter":"THE CITY UNDER FIRE","name":"CIVIC Shadow Convoy","type":"COLLECT_CASH","target":Vector3(560,0,-600),"brief":"The operation needs fresh funds. Recover $100 in cash pickups to pay the next source and keep the investigation moving.","progress":"Collect $100 in cash pickups","reward":12935},
	{"chapter":"THE LAST EMPIRE","name":"EMPIRE Broken Witness","type":"DRIVE_TO","target":Vector3(0,0,880),"brief":"The evidence now points directly at Hale's inner circle. His remaining allies are trying to erase every trace. Drive to the location, secure the lead and report back to MAYA.","progress":"Drive to the marked meeting point","reward":13050},
	{"chapter":"THE LAST EMPIRE","name":"EMPIRE Silent Route","type":"ON_FOOT","target":Vector3(-640,0,-720),"brief":"An informant has agreed to meet. Secure the final lead and bring the operation to a close. Leave your vehicle outside the area and approach the meeting point on foot.","progress":"Exit your vehicle and reach the marker on foot","reward":13165},
	{"chapter":"THE LAST EMPIRE","name":"EMPIRE Hidden Signal","type":"DRIVE_DISTANCE","target":Vector3(1040,0,120),"brief":"A moving contact has information about Hale's inner circle. Cover the route in your vehicle and reach the rendezvous.","progress":"Drive at least 250 metres and reach the rendezvous","reward":13280},
	{"chapter":"THE LAST EMPIRE","name":"EMPIRE Last Account","type":"ESCAPE_POLICE","target":Vector3(-240,0,160),"brief":"The latest lead has exposed your position. Draw the police away from Hale's inner circle and clear your wanted level.","progress":"Trigger a police pursuit, then escape and clear your wanted level","reward":13395},
	{"chapter":"THE LAST EMPIRE","name":"EMPIRE Cold Shipment","type":"COLLECT_CASH","target":Vector3(80,0,-320),"brief":"The operation needs fresh funds. Recover $100 in cash pickups to pay the next source and keep the investigation moving.","progress":"Collect $100 in cash pickups","reward":13510},
	{"chapter":"THE LAST EMPIRE","name":"EMPIRE Burning Contact","type":"DRIVE_TO","target":Vector3(200,0,360),"brief":"The evidence now points directly at Hale's inner circle. His remaining allies are trying to erase every trace. Drive to the location, secure the lead and report back to MAYA.","progress":"Drive to the marked meeting point","reward":13625},
	{"chapter":"THE LAST EMPIRE","name":"EMPIRE Midnight Evidence","type":"ENTER_CAR","target":Vector3(-440,0,-120),"brief":"The getaway vehicle is ready near Hale's inner circle. Get behind the wheel and move before the security team closes the area.","progress":"Enter the driver's seat of your vehicle","reward":13740},
	{"chapter":"THE LAST EMPIRE","name":"EMPIRE False Safehouse","type":"DRIVE_TO","target":Vector3(480,0,-240),"brief":"The evidence now points directly at Hale's inner circle. His remaining allies are trying to erase every trace. Drive to the location, secure the lead and report back to MAYA.","progress":"Drive to the marked meeting point","reward":13855},
	{"chapter":"THE LAST EMPIRE","name":"EMPIRE Vanishing Manifest","type":"ON_FOOT","target":Vector3(-200,0,560),"brief":"An informant has agreed to meet. Secure the final lead and bring the operation to a close. Leave your vehicle outside the area and approach the meeting point on foot.","progress":"Exit your vehicle and reach the marker on foot","reward":13970},
	{"chapter":"THE LAST EMPIRE","name":"EMPIRE Crimson Exchange","type":"DRIVE_DISTANCE","target":Vector3(-240,0,-640),"brief":"A moving contact has information about Hale's inner circle. Cover the route in your vehicle and reach the rendezvous.","progress":"Drive at least 250 metres and reach the rendezvous","reward":14085},
	{"chapter":"THE LAST EMPIRE","name":"EMPIRE Final Contract","type":"ESCAPE_POLICE","target":Vector3(680,0,320),"brief":"The latest lead has exposed your position. Draw the police away from Hale's inner circle and clear your wanted level.","progress":"Trigger a police pursuit, then escape and clear your wanted level","reward":14200},
	{"chapter":"THE LAST EMPIRE","name":"EMPIRE Shadow Convoy","type":"COLLECT_CASH","target":Vector3(-760,0,240),"brief":"The operation needs fresh funds. Recover $100 in cash pickups to pay the next source and keep the investigation moving.","progress":"Collect $100 in cash pickups","reward":14315}
]

var mission_index := 0
var completed := false
var failed := false
var player: Node3D
var car: Node3D
var world: Node
var mission_titles: Array[String] = []
var targets: Array[Vector3] = []
var drive_distance := 0.0
var last_position := Vector3.ZERO
var marker: MeshInstance3D
var police_was_active := false
var cash_at_start := 0
var status_refresh_timer := 0.0
var mission_attempts := 1
var dialogue_lines: Array = []
var dialogue_cursor := 0
var dialogue_active := false
var checkpoint_player_transform := Transform3D.IDENTITY
var checkpoint_car_transform := Transform3D.IDENTITY
var checkpoint_valid := false
var checkpoint_player_was_driving := false
# A retry restores the complete mission-start gameplay state, not just transforms.
var checkpoint_player_health := 100
var checkpoint_player_stamina := 100.0
var checkpoint_player_ammo := 12
var checkpoint_player_weapon_index := 0
var checkpoint_player_weapon_ammo: Array[int] = [12, 60, 8]
var checkpoint_player_weapon_reserve: Array[int] = [48, 180, 24]
var checkpoint_car_health := 100
var checkpoint_car_fuel := 100.0
var checkpoint_car_nitro := 100.0
var checkpoint_car_tyre_condition := 100.0
var checkpoint_car_engine_temperature := 35.0
var checkpoint_wanted_level := 0
var mission_elapsed := 0.0
var mission_peak_wanted := 0
var mission_start_car_health := 100
var mission_start_player_health := 100
var mission_player_damaged := false
var mission_car_damaged := false
var heist_phase := 0
var heist_loot_secured := false
var heist_route := "STEALTH"
var heist_choice_pending := false
var mission_last_player_health := 100
var mission_last_car_health := 100
var campaign_stats := {
	"completed": 0,
	"failed": 0,
	"perfect": 0,
	"streak": 0,
	"best_streak": 0,
	"stars": 0,
	"bonus_cash": 0,
	"attempts": 0,
	"mission_records": {},
	"heist_routes": {"STEALTH": 0, "LOUD": 0}
}
var last_result_summary := ""

func _ready() -> void:
	_build_campaign()
	marker = MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.5
	mesh.bottom_radius = 1.5
	mesh.height = 0.2
	marker.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.1, 0.95, 0.35)
	material.emission_enabled = true
	material.emission = Color(0.05, 0.8, 0.18)
	marker.material_override = material
	add_child(marker)
	if completed:
		marker.visible = false
		mission_updated.emit("CAMPAIGN COMPLETE", "All 120 original story missions finished. The city is yours.")
	else:
		mission_index = clampi(mission_index, 0, CAMPAIGN_LENGTH - 1)
		marker.position = targets[mission_index] + Vector3.UP * 0.25
		_reset_objective_tracking()
		_capture_mission_checkpoint()
		mission_updated.emit(mission_titles[mission_index], _progress_text() + "\n" + last_result_summary)
		_begin_opening_dialogue()

func _build_campaign() -> void:
	var outer_targets := [
		Vector3(-82,0,-1230), Vector3(82,0,-1270), Vector3(1060,0,-1150), Vector3(1175,0,-1050),
		Vector3(1190,0,-70), Vector3(1310,0,70), Vector3(1050,0,1110), Vector3(1180,0,1180),
		Vector3(-75,0,1200), Vector3(80,0,1300), Vector3(-1150,0,1050), Vector3(-1050,0,1180),
		Vector3(-1300,0,-70), Vector3(-1190,0,75), Vector3(-1190,0,-1180), Vector3(-1040,0,-1080)
	]
	var city_route := [
		Vector3(0,0,-40), Vector3(-80,0,-80), Vector3(180,0,-220), Vector3(-220,0,-220),
		Vector3(-220,0,180), Vector3(180,0,180), Vector3(220,0,220), Vector3(220,0,20),
		Vector3(-220,0,20), Vector3(0,0,40), Vector3(400,0,-400), Vector3(-400,0,-400),
		Vector3(-400,0,400), Vector3(400,0,400), Vector3(560,0,0), Vector3(0,0,-560)
	]
	for i in range(CAMPAIGN_LENGTH):
		var chapter := mini(i / 12, CHAPTERS.size() - 1)
		var chapter_mission := i % 12
		var point: Vector3
		if i < 18:
			point = city_route[(i * 7 + chapter * 3) % city_route.size()]
		elif i % 3 == 0:
			point = outer_targets[(i / 3) % outer_targets.size()]
		else:
			var ring := 120.0 + float((i * 83) % 430)
			var angle := float(i) * 2.399963
			point = Vector3(cos(angle) * ring, 0, sin(angle) * ring)
		if i < AUTHORED_OPENING_MISSIONS.size():
			var authored: Dictionary = AUTHORED_OPENING_MISSIONS[i]
			point = authored["target"]
			mission_titles.append("%02d. %s — %s" % [i + 1, authored["chapter"], authored["name"]])
		else:
			mission_titles.append("%02d. %s — %s" % [i + 1, CHAPTERS[chapter], MISSION_NAMES[chapter_mission]])
		targets.append(point)
	for heist_index in range(HEIST_MISSIONS.size()):
		var campaign_index: int = HEIST_CAMPAIGN_INDICES[heist_index]
		var heist: Dictionary = HEIST_MISSIONS[heist_index]
		mission_titles[campaign_index] = "%02d. %s — %s" % [campaign_index + 1, heist["chapter"], heist["name"]]
		targets[campaign_index] = heist["target"]

func _heist_index_for_mission(index: int) -> int:
	return HEIST_CAMPAIGN_INDICES.find(index)

func _objective_type() -> String:
	if _heist_index_for_mission(mission_index) >= 0:
		return "HEIST"
	if mission_index < AUTHORED_OPENING_MISSIONS.size():
		return str(AUTHORED_OPENING_MISSIONS[mission_index]["type"])
	return MISSION_TYPES[mission_index % MISSION_TYPES.size()]

func _process(delta: float) -> void:
	if completed or failed or player == null or car == null or dialogue_active:
		return
	if marker:
		marker.rotate_y(delta * 1.8)
	mission_elapsed += delta
	var observed_player_health := int(player.get("health"))
	var observed_car_health := int(car.get("health"))
	if observed_player_health < mission_last_player_health:
		mission_player_damaged = true
	if observed_car_health < mission_last_car_health:
		mission_car_damaged = true
	mission_last_player_health = observed_player_health
	mission_last_car_health = observed_car_health
	if world:
		mission_peak_wanted = maxi(mission_peak_wanted, int(world.get("wanted_level")))
	status_refresh_timer += delta
	if status_refresh_timer >= 0.25:
		status_refresh_timer = 0.0
		objective_progress_changed.emit(_objective_status_text())
	match _objective_type():
		"ENTER_CAR":
			if car.get("driver") == player:
				_advance()
		"DRIVE_DISTANCE":
			if car.get("driver") == player:
				drive_distance += car.global_position.distance_to(last_position)
				last_position = car.global_position
				var distance_complete := drive_distance >= 250.0
				var destination_complete := true
				if mission_index < AUTHORED_OPENING_MISSIONS.size():
					destination_complete = car.global_position.distance_to(targets[mission_index]) < 24.0
				if distance_complete and destination_complete:
					_advance()
			else:
				last_position = car.global_position
		"DRIVE_TO":
			if car.get("driver") == player and car.global_position.distance_to(targets[mission_index]) < 12.0:
				_advance()
		"ESCAPE_POLICE":
			var current_wanted := int(world.get("wanted_level")) if world else 0
			if current_wanted > 0:
				police_was_active = true
			elif police_was_active:
				_advance()
		"ON_FOOT":
			if car.get("driver") != player and player.global_position.distance_to(targets[mission_index]) < 10.0:
				_advance()
		"COLLECT_CASH":
			var current_cash := int(world.get("cash_total")) if world else cash_at_start
			if current_cash >= cash_at_start + 100:
				_advance()
		"HEIST":
			if heist_phase == 0 and car.get("driver") != player and player.global_position.distance_to(targets[mission_index]) < 12.0:
				heist_phase = 1
				if marker:
					marker.position = targets[mission_index] + Vector3.UP * 0.25
				mission_updated.emit(mission_titles[mission_index], _progress_text())
				objective_progress_changed.emit(_objective_status_text())
			elif heist_phase == 2 and car.get("driver") == player and car.global_position.distance_to(_heist_escape_target()) < 18.0:
				var wanted_now := int(world.get("wanted_level")) if world else 0
				if wanted_now == 0:
					_advance()

func fail_current_mission(reason: String = "PLAYER DOWN") -> void:
	if completed or failed:
		return
	failed = true
	campaign_stats["failed"] = int(campaign_stats["failed"]) + 1
	campaign_stats["streak"] = 0
	campaign_stats_changed.emit(campaign_stats.duplicate(true))
	mission_updated.emit("MISSION FAILED", reason + "\nPress R or use RETRY MISSION to try again.")
	objective_progress_changed.emit("MISSION FAILED — RESTART REQUIRED")

func retry_current_mission() -> void:
	if completed or (dialogue_active and not failed):
		return
	dialogue_active = false
	dialogue_lines.clear()
	dialogue_changed.emit("", "", false, 0, 0)
	failed = false
	mission_attempts += 1
	campaign_stats["attempts"] = int(campaign_stats["attempts"]) + 1
	campaign_stats_changed.emit(campaign_stats.duplicate(true))
	attempt_count_changed.emit(mission_attempts)
	_restore_mission_checkpoint()
	_reset_objective_tracking()
	if marker:
		marker.position = targets[mission_index] + Vector3.UP * 0.25
		marker.visible = true
	mission_updated.emit(mission_titles[mission_index], _progress_text() + "\nCHECKPOINT RESTARTED — ATTEMPT %d" % mission_attempts)
	objective_progress_changed.emit(_objective_status_text())

func _objective_status_text() -> String:
	if completed:
		return "CAMPAIGN COMPLETE"
	var core := _objective_status_core()
	var optional_hint := _optional_objective_hint()
	var career := "CAREER: %d MISSIONS • %d STARS • PERFECT %d • STREAK %d • BEST %d" % [int(campaign_stats["completed"]), int(campaign_stats["stars"]), int(campaign_stats["perfect"]), int(campaign_stats["streak"]), int(campaign_stats["best_streak"])]
	var result_line := ("\n" + last_result_summary) if not last_result_summary.is_empty() else ""
	return core + "\nBONUS OBJECTIVE: " + optional_hint + "\n" + career + "\n" + _campaign_record_summary() + result_line

func _objective_status_core() -> String:
	if _objective_type() == "HEIST":
		match heist_phase:
			0:
				return "HEIST: APPROACH THE TARGET ON FOOT"
			1:
				return "HEIST: PRESS G TO SECURE THE EVIDENCE"
			2:
				return "HEIST: ESCAPE TO THE EXTRACTION MARKER"
	match _objective_type():
		"ENTER_CAR":
			return "STATUS: FIND YOUR VEHICLE"
		"DRIVE_DISTANCE":
			var remaining := maxf(0.0, 250.0 - drive_distance)
			var destination_distance := car.global_position.distance_to(targets[mission_index]) if car else 0.0
			return "DRIVE: %d / 250 m   •   DESTINATION: %d m" % [int(minf(drive_distance, 250.0)), int(destination_distance)]
		"DRIVE_TO":
			var drive_to_distance := car.global_position.distance_to(targets[mission_index]) if car else 0.0
			return "DESTINATION: %d m away" % int(drive_to_distance)
		"ESCAPE_POLICE":
			return "STATUS: %s" % ("LOSE THE POLICE" if int(world.get("wanted_level")) > 0 else ("TRIGGER A PURSUIT" if not police_was_active else "ESCAPED — COMPLETE"))
		"ON_FOOT":
			return "STATUS: %s" % ("ON FOOT — REACH THE MARKER" if car.get("driver") != player else "EXIT YOUR VEHICLE")
		"COLLECT_CASH":
			var current_cash := int(world.get("cash_total")) if world else cash_at_start
			return "CASH COLLECTED: $%d / $100" % maxi(0, current_cash - cash_at_start)
	return "FOLLOW THE GREEN MARKER"

func _record_mission_result(completed_index: int, stars: int, optional_complete: bool) -> void:
	var records: Dictionary = campaign_stats.get("mission_records", {})
	var key := str(completed_index + 1)
	var record: Dictionary = records.get(key, {})
	if _heist_index_for_mission(completed_index) >= 0:
		record["last_route"] = heist_route
	record["completions"] = int(record.get("completions", 0)) + 1
	record["attempts"] = int(record.get("attempts", 0)) + mission_attempts
	record["best_stars"] = maxi(int(record.get("best_stars", 0)), stars)
	record["last_stars"] = stars
	record["last_time"] = mission_elapsed
	record["optional_completions"] = int(record.get("optional_completions", 0)) + (1 if optional_complete else 0)
	var previous_best := float(record.get("best_time", 0.0))
	if previous_best <= 0.0 or mission_elapsed < previous_best:
		record["best_time"] = mission_elapsed
	records[key] = record
	campaign_stats["mission_records"] = records

func get_mission_record(mission_number: int) -> Dictionary:
	if mission_number < 1 or mission_number > CAMPAIGN_LENGTH:
		return {}
	var records: Dictionary = campaign_stats.get("mission_records", {})
	var record: Variant = records.get(str(mission_number), {})
	return record.duplicate(true) if record is Dictionary else {}

func _campaign_record_summary() -> String:
	var records: Dictionary = campaign_stats.get("mission_records", {})
	var recorded_missions := 0
	var fastest := 0.0
	for value in records.values():
		if not value is Dictionary:
			continue
		if int(value.get("completions", 0)) > 0:
			recorded_missions += 1
			var best_time := float(value.get("best_time", 0.0))
			if best_time > 0.0 and (fastest <= 0.0 or best_time < fastest):
				fastest = best_time
	var fastest_text := "%0.1fs" % fastest if fastest > 0.0 else "--"
	return "MISSION RECORDS: %d / %d • FASTEST CLEAR: %s" % [recorded_missions, CAMPAIGN_LENGTH, fastest_text]

func _optional_objective_hint() -> String:
	if _objective_type() == "HEIST":
		return "Recover the objective without taking damage; escape within 180 seconds"
	if mission_index < AUTHORED_OPENING_MISSIONS.size():
		match str(AUTHORED_OPENING_MISSIONS[mission_index]["type"]):
			"COLLECT_CASH":
				return "Collect $100 within 120 seconds for an extra $350"
			"ESCAPE_POLICE":
				return "Keep wanted level at 2 stars or less; escape within 150s"
			"DRIVE_DISTANCE":
				return "Finish within 150s and protect your vehicle"
			"DRIVE_TO":
				return "Reach the destination within 120s with minimal vehicle damage"
			"ON_FOOT":
				return "Reach the contact within 120s without taking damage or gaining wanted stars"
			"ENTER_CAR":
				return "Get into your vehicle within 120s without taking damage"
			_:
				return "Complete within 120 seconds for an extra $350"
	return "Complete within 150 seconds on your first attempt for an extra $350"

func _optional_objective_complete() -> bool:
	if _objective_type() == "HEIST":
		var wanted := int(world.get("wanted_level")) if world else 0
		return heist_loot_secured and mission_elapsed <= 180.0 and not mission_player_damaged and wanted == 0
	if mission_index < AUTHORED_OPENING_MISSIONS.size():
		var mission_type := str(AUTHORED_OPENING_MISSIONS[mission_index]["type"])
		match mission_type:
			"COLLECT_CASH":
				var current_cash := int(world.get("cash_total")) if world else cash_at_start
				return current_cash >= cash_at_start + 100 and mission_elapsed <= 120.0
			"ESCAPE_POLICE":
				return mission_peak_wanted <= 2 and mission_elapsed <= 150.0
			"DRIVE_DISTANCE":
				return mission_elapsed <= 150.0 and not mission_car_damaged and (int(car.get("health")) if car else 0) >= mission_start_car_health - 15
			"DRIVE_TO":
				return mission_elapsed <= 120.0 and not mission_car_damaged and (int(car.get("health")) if car else 0) >= mission_start_car_health - 10
			"ON_FOOT":
				return mission_elapsed <= 120.0 and not mission_player_damaged and (int(world.get("wanted_level")) if world else 0) == 0
			"ENTER_CAR":
				return mission_elapsed <= 120.0 and not mission_player_damaged
			_:
				return mission_elapsed <= 120.0
	return mission_elapsed <= 150.0 and mission_attempts == 1

func restore_campaign_stats(stats: Dictionary) -> void:
	for key in campaign_stats.keys():
		if not stats.has(key):
			continue
		if key in ["mission_records", "heist_routes"]:
			var saved_records: Variant = stats[key]
			if saved_records is Dictionary:
				campaign_stats[key] = saved_records.duplicate(true)
		else:
			campaign_stats[key] = maxi(0, int(stats[key]))
	campaign_stats["streak"] = mini(int(campaign_stats["streak"]), int(campaign_stats["completed"]))

func _capture_mission_checkpoint() -> void:
	if player == null or car == null:
		checkpoint_valid = false
		return
	checkpoint_player_transform = player.global_transform
	checkpoint_car_transform = car.global_transform
	checkpoint_player_was_driving = car.get("driver") == player
	checkpoint_player_health = int(player.get("health"))
	checkpoint_player_stamina = float(player.get("stamina"))
	checkpoint_player_ammo = int(player.get("ammo"))
	checkpoint_player_weapon_ammo = player.get("weapon_ammo").duplicate()
	checkpoint_player_weapon_index = int(player.get("weapon_index"))
	checkpoint_player_weapon_reserve = player.get("weapon_reserve").duplicate()
	checkpoint_car_health = int(car.get("health"))
	checkpoint_car_fuel = float(car.get("fuel"))
	checkpoint_car_nitro = float(car.get("nitro"))
	checkpoint_car_tyre_condition = float(car.get("tyre_condition"))
	checkpoint_car_engine_temperature = float(car.get("engine_temperature"))
	checkpoint_wanted_level = int(world.get("wanted_level")) if world else 0
	checkpoint_valid = true

func _restore_mission_checkpoint() -> void:
	if not checkpoint_valid or player == null or car == null:
		return
	if car.get("driver") == player and not checkpoint_player_was_driving:
		car.call("exit_vehicle")
	car.global_transform = checkpoint_car_transform
	if checkpoint_player_was_driving and car.get("driver") != player:
		car.call("enter_vehicle", player)
	player.global_transform = checkpoint_player_transform
	# Restore health, weapon inventory and vehicle condition for fair retries.
	player.set("health", mini(checkpoint_player_health, int(player.get("max_health"))))
	player.set("stamina", checkpoint_player_stamina)
	player.set("weapon_ammo", checkpoint_player_weapon_ammo.duplicate())
	player.set("weapon_reserve", checkpoint_player_weapon_reserve.duplicate())
	player.set("weapon_index", checkpoint_player_weapon_index)
	player.set("ammo", checkpoint_player_ammo)
	if player.has_signal("health_changed"):
		player.emit_signal("health_changed", int(player.get("health")))
	if player.has_signal("ammo_changed"):
		player.emit_signal("ammo_changed", int(player.get("ammo")))
	if player.has_signal("weapon_changed"):
		var weapon_names: Array = player.get("weapon_names")
		var weapon_capacity: Array = player.get("weapon_capacity")
		var weapon_name := str(weapon_names[checkpoint_player_weapon_index]) if checkpoint_player_weapon_index < weapon_names.size() else "WEAPON"
		var weapon_limit := int(weapon_capacity[checkpoint_player_weapon_index]) if checkpoint_player_weapon_index < weapon_capacity.size() else 0
		player.emit_signal("weapon_changed", weapon_name, int(player.get("ammo")), weapon_limit)
	car.set("health", checkpoint_car_health)
	car.set("fuel", checkpoint_car_fuel)
	car.set("nitro", checkpoint_car_nitro)
	car.set("tyre_condition", checkpoint_car_tyre_condition)
	car.set("engine_temperature", checkpoint_car_engine_temperature)
	car.set("overheating", checkpoint_car_engine_temperature >= 100.0)
	car.set("engine_on", checkpoint_car_fuel > 0.0 and checkpoint_car_health > 0)
	car.set("current_speed", 0.0)
	car.set("velocity", Vector3.ZERO)
	if car.has_method("_update_damage_deformation"):
		car.call("_update_damage_deformation")
	if car.has_signal("vehicle_health_changed"):
		car.emit_signal("vehicle_health_changed", checkpoint_car_health)
	if world:
		world.set("wanted_level", checkpoint_wanted_level)
	player.set("velocity", Vector3.ZERO)
	if player.has_method("reset_motion_state"):
		player.call("reset_motion_state")

func _reset_objective_tracking() -> void:
	drive_distance = 0.0
	heist_phase = 0
	heist_loot_secured = false
	last_position = car.global_position if car else Vector3.ZERO
	police_was_active = false
	cash_at_start = int(world.get("cash_total")) if world else 0
	mission_elapsed = 0.0
	mission_peak_wanted = 0
	mission_start_car_health = int(car.get("health")) if car else 100
	mission_start_player_health = int(player.get("health")) if player else 100
	mission_player_damaged = false
	mission_car_damaged = false
	mission_last_player_health = mission_start_player_health
	mission_last_car_health = mission_start_car_health

func _begin_opening_dialogue() -> void:
	var heist_index := _heist_index_for_mission(mission_index)
	if heist_index >= 0:
		heist_route = "STEALTH"
		heist_choice_pending = true
		dialogue_active = true
		var heist: Dictionary = HEIST_MISSIONS[heist_index]
		dialogue_changed.emit("MAYA", "%s. Choose your approach: 1 — QUIET ENTRY (clean escape bonus); 2 — FORCE ENTRY (higher risk, larger payout)." % str(heist["brief"]), true, 1, 1)
		return
	if mission_index >= 21 and mission_index % 12 == 0:
		var chapter_index := clampi(int(mission_index / 12) - 2, 0, CHAPTER_BRIEFINGS.size() - 1)
		dialogue_lines = CHAPTER_BRIEFINGS[chapter_index]
		dialogue_cursor = 0
		dialogue_active = true
		_emit_current_dialogue()
		return
	if mission_index >= OPENING_DIALOGUE.size():
		dialogue_active = false
		dialogue_changed.emit("", "", false, 0, 0)
		return
	dialogue_lines = OPENING_DIALOGUE[mission_index]
	dialogue_cursor = 0
	dialogue_active = true
	_emit_current_dialogue()

func _emit_current_dialogue() -> void:
	if dialogue_cursor >= dialogue_lines.size():
		dialogue_active = false
		dialogue_changed.emit("", "", false, 0, 0)
		return
	var entry: Dictionary = dialogue_lines[dialogue_cursor]
	dialogue_changed.emit(
		str(entry["speaker"]),
		str(entry["line"]),
		true,
		dialogue_cursor + 1,
		dialogue_lines.size()
	)

func _heist_escape_target() -> Vector3:
	return HEIST_MISSIONS[_heist_index_for_mission(mission_index)]["escape"]

func _choose_heist_route(route: String) -> void:
	if not heist_choice_pending or route not in ["STEALTH", "LOUD"]:
		return
	heist_route = route
	heist_choice_pending = false
	var route_counts: Dictionary = campaign_stats.get("heist_routes", {"STEALTH": 0, "LOUD": 0})
	route_counts[route] = int(route_counts.get(route, 0)) + 1
	campaign_stats["heist_routes"] = route_counts
	campaign_stats_changed.emit(campaign_stats.duplicate(true))
	if route == "STEALTH":
		dialogue_lines = [
			{"speaker":"MAYA","line":"Keep your head down. Cameras cover the loading bay; stay out of sight and keep the getaway clean."},
			{"speaker":"MAYA","line":"Take the evidence, then meet me at the service road. If the sirens stay quiet, we keep the full bonus."}
		]
	else:
		dialogue_lines = [
			{"speaker":"MAYA","line":"No time for subtlety. Get inside, take the evidence and don't stop for anyone."},
			{"speaker":"MAYA","line":"Security will call it in. The extraction point is the service road; get there fast and bring the larger cut home."}
		]
	dialogue_cursor = 0
	dialogue_active = true
	_emit_current_dialogue()
	mission_updated.emit(mission_titles[mission_index], _progress_text() + "\nAPPROACH: " + route)
	objective_progress_changed.emit(_objective_status_text())

func _interact_with_heist() -> void:
	if _objective_type() != "HEIST" or heist_phase != 1 or player == null:
		return
	if player.global_position.distance_to(targets[mission_index]) > 14.0:
		return
	heist_loot_secured = true
	heist_phase = 2
	if heist_route == "LOUD" and world and world.has_method("_start_police_chase"):
		world.call("_start_police_chase")
	if marker:
		marker.position = _heist_escape_target() + Vector3.UP * 0.25
	mission_updated.emit(mission_titles[mission_index], _progress_text() + "\nLEDGER SECURED — REACH THE EXTRACTION POINT")
	objective_progress_changed.emit(_objective_status_text())

func advance_dialogue() -> void:
	if not dialogue_active:
		return
	dialogue_cursor += 1
	_emit_current_dialogue()

func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if heist_choice_pending and event.keycode in [KEY_1, KEY_2]:
		_choose_heist_route("STEALTH" if event.keycode == KEY_1 else "LOUD")
		get_viewport().set_input_as_handled()
		return
	if not dialogue_active and not failed and _objective_type() == "HEIST" and event.keycode == KEY_G:
		_interact_with_heist()
		get_viewport().set_input_as_handled()
		return
	if event.keycode == KEY_R and (not dialogue_active or failed):
		retry_current_mission()
		get_viewport().set_input_as_handled()
		return
	if not dialogue_active:
		return
	if event.keycode in [KEY_E, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		advance_dialogue()
		get_viewport().set_input_as_handled()

func _advance() -> void:
	failed = false
	var completed_index := mission_index
	var optional_complete := _optional_objective_complete()
	var stars := 3 if mission_attempts == 1 and optional_complete else (2 if mission_attempts <= 2 else 1)
	var base_payout := 150 + (completed_index + 1) * 35
	var heist_index := _heist_index_for_mission(completed_index)
	if heist_index >= 0:
		base_payout = int(HEIST_MISSIONS[heist_index]["reward"])
		if heist_route == "LOUD":
			base_payout += 1200
	elif completed_index < AUTHORED_OPENING_MISSIONS.size():
		base_payout = int(AUTHORED_OPENING_MISSIONS[completed_index]["reward"])
	var bonus := 350 if optional_complete else 0
	_record_mission_result(completed_index, stars, optional_complete)
	campaign_stats["completed"] = int(campaign_stats["completed"]) + 1
	campaign_stats["streak"] = int(campaign_stats["streak"]) + 1
	campaign_stats["best_streak"] = maxi(int(campaign_stats["best_streak"]), int(campaign_stats["streak"]))
	campaign_stats["stars"] = int(campaign_stats["stars"]) + stars
	if stars == 3:
		campaign_stats["perfect"] = int(campaign_stats["perfect"]) + 1
	campaign_stats["bonus_cash"] = int(campaign_stats["bonus_cash"]) + bonus
	campaign_stats_changed.emit(campaign_stats.duplicate(true))
	last_result_summary = "LAST RESULT: %d/3 STARS • %s • +$%d BONUS" % [stars, "OPTIONAL OBJECTIVE COMPLETE" if optional_complete else "MAIN OBJECTIVE COMPLETE", bonus]
	mission_index += 1
	reward_earned.emit(base_payout + bonus)
	if mission_index >= CAMPAIGN_LENGTH:
		completed = true
		if marker:
			marker.visible = false
		reward_earned.emit(25000)
		mission_updated.emit("CAMPAIGN COMPLETE", "All 120 original story missions finished. Final empire bonus: $25,000!")
		progress_changed.emit(CAMPAIGN_LENGTH - 1, true)
		return
	mission_attempts = 1
	attempt_count_changed.emit(mission_attempts)
	_reset_objective_tracking()
	_capture_mission_checkpoint()
	if marker:
		marker.position = targets[mission_index] + Vector3.UP * 0.25
	progress_changed.emit(mission_index, false)
	mission_updated.emit(mission_titles[mission_index], _progress_text())
	_begin_opening_dialogue()

func _progress_text() -> String:
	if _objective_type() == "HEIST":
		var heist: Dictionary = HEIST_MISSIONS[_heist_index_for_mission(mission_index)]
		match heist_phase:
			0:
				return str(heist["brief"]) + "\nOBJECTIVE: Choose an approach, leave your vehicle and reach the marked entrance on foot."
			1:
				return "The entrance is clear. Press G near the marker to secure the ledger or transfer drive."
			2:
				return "The evidence is secured. Return to your car and drive to the extraction marker."
	if mission_index < AUTHORED_OPENING_MISSIONS.size():
		var authored: Dictionary = AUTHORED_OPENING_MISSIONS[mission_index]
		var objective := str(authored["progress"])
		if str(authored["type"]) == "DRIVE_DISTANCE":
			objective += " and reach the northside destination"
		return str(authored["brief"]) + "\nOBJECTIVE: " + objective
	match _objective_type():
		"ENTER_CAR":
			return "Enter your red car"
		"DRIVE_DISTANCE":
			return "Drive 250 metres in your car"
		"DRIVE_TO":
			return "Drive to the green mission marker"
		"ESCAPE_POLICE":
			return "Press F to trigger a police chase, then escape"
		"ON_FOOT":
			return "Leave the car and reach the green marker on foot"
		"COLLECT_CASH":
			return "Collect $100 in cash"
	return "Follow the mission marker"
