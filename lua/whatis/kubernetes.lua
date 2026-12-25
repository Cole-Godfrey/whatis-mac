-- what kubernetes writes into its lists, events and settings. behind a | is what helps next.
-- names with a ? also mean other things outside of kubernetes, and a line with # only starts a new topic
local M = {}

-- something is wrong or takes its time, and the name says it on its own
M.trouble = [[
# pods and their containers
PodInitializing its containers start after the init containers
ContainerCreating the node gets its images, its volumes and its network ready | if that takes long, kubectl describe pod says what's missing
CrashLoopBackOff it keeps ending, so kubernetes waits longer before each new start, up to 5 minutes | kubectl logs --previous shows what it wrote before it ended, and kubectl describe pod has the exit code
OOMKilled memory ran out, most of the time because the container hit its limit, so the kernel ended it | raise resources.limits.memory, or find out what needs that much. if it was below its limit, the node itself was full
CreateContainerConfigError something it needs isn't there, often a configmap, a secret or a key in one | kubectl describe pod names it. it also happens when runAsNonRoot is on and the image runs as root
CreateContainerError the container couldn't be created, for example because the image has no command or a path can't be mounted | kubectl describe pod has the whole message
RunContainerError the container is there but couldn't start, often because its command isn't in the image | kubectl describe pod has the whole message
ContainerCannotRun the container is there but couldn't start, often because its command isn't in the image
KillContainerError the container couldn't be stopped
RemoveContainerError the container couldn't be removed
PreCreateHookError a hook of the node failed before the container was created
PreStartHookError a hook of the node failed before the container started
PostStartHookError its postStart hook failed, so the container was stopped
FailedPostStartHook its postStart hook failed, so the container gets stopped
FailedPreStopHook its preStop hook failed. the container gets stopped anyway
ContainerStatusUnknown the container was gone before anyone saw how it ended, often because the node restarted or the pod was evicted
UnexpectedAdmissionError the node refused the pod, often because a gpu or another device wasn't free | kubernetes doesn't try again with this pod. its deployment or job makes a new one
OutOfcpu the node had no room for its cpu requests when it got there | kubernetes doesn't try again with this pod. its deployment or job makes a new one
OutOfmemory the node had no room for its memory requests when it got there | kubernetes doesn't try again with this pod. its deployment or job makes a new one
OutOfpods the node already had as many pods as it may run, which is 110 if nobody changed it | kubernetes doesn't try again with this pod. its deployment or job makes a new one
OutOfephemeral-storage the node had no room for the disk it asks for when it got there
TopologyAffinityError the node couldn't give it cpus and devices that are close to each other (numa)
SMTAlignmentError this node only gives out whole cores, so the number of cpus has to be even
SysctlForbidden it sets a kernel option that this node doesn't allow
PodOSNotSupported the pod is for windows and the node runs linux, or the other way around
PodOSSelectorNodeLabelDoesNotMatch the pod is for windows and the node runs linux, or the other way around
?NodeShutdown the node is shutting down, so it takes no more pods
?NodeLost the node stopped answering, so nobody knows what the pod is doing
ContainersNotReady not all of its containers are ready
ContainersNotInitialized its init containers aren't done
ReadinessGatesNotReady something in its readinessGates isn't true yet
UnknownContainerStatuses nobody knows how its containers are doing
ExceededGracePeriod it didn't stop in time, so it gets killed
FailedKillPod the pod couldn't be stopped, often because its network couldn't be taken down
FailedCreatePodContainer the container couldn't be created
ResizeInfeasible the node can never give the pod that much
ResizeDeferred the node can't give the pod that much right now
DisruptionTarget the pod is about to go, for example for a drain, a full node or a more important pod
TerminationByKubelet its node stops the pod, because it's full or shutting down
PreemptionByScheduler the pod makes room for one with a higher priority
EvictionByEvictionAPI kubectl drain or something else asked the pod to go
DeletionByTaintManager the pod has to go, because its node has a taint that it doesn't tolerate
DeletionByPodGC the pod gets cleaned up, for example because its node is gone
InsufficientPods too few pods are ready, so none of them may be taken away
# images
ImagePullBackOff the image can't be pulled, so kubernetes waits longer before each new try, up to 5 minutes | often the name or the tag is wrong, or a private registry needs imagePullSecrets. kubectl describe pod says which
ErrImagePull the image couldn't be pulled | often the name or the tag is wrong, or a private registry needs imagePullSecrets. kubectl describe pod says which
ErrImageNeverPull the image isn't on this node, and imagePullPolicy: Never keeps kubernetes from getting it
InvalidImageName the name of the image isn't valid. a capital letter or a space is enough for that
ImageInspectError the image is on the node, but it couldn't be read
?RegistryUnavailable the registry didn't answer
?SignatureValidationFailed the signature of the image is missing or wrong, and this node only takes signed ones
ImageVolumeMountFailed the image that should be a volume couldn't be mounted
FailedToRetrieveImagePullSecret a secret from imagePullSecrets isn't there, so the image gets pulled without a login
# finding a node
FailedScheduling no node fits for the pod | kubectl describe pod counts the reasons for each node
Unschedulable no node fits for the pod right now | kubectl describe pod counts the reasons for each node
SchedulingGated it waits until its schedulingGates are taken away
?SchedulerError the scheduler had a problem of its own with the pod
NotTriggerScaleUp one more node wouldn't help the pod either, so the cluster doesn't grow
TriggeredScaleUp a new node is on its way for the pod
# deployments and autoscalers
ProgressDeadlineExceeded the new pods weren't ready in time, which is 10 minutes if progressDeadlineSeconds isn't set. old ones keep running | kubectl get pods shows what's wrong with the new ones, and kubectl rollout undo goes back
MinimumReplicasUnavailable fewer pods are ready than it needs
ReplicaSetCreateError the new version couldn't be created
FailedGetResourceMetric it can't see how much the pods use. metrics-server is missing, or they have no resources.requests
FailedComputeMetricsReplicas it can't tell how many pods it needs, because it has no numbers about them
FailedGetPodsMetric the metric of the pods isn't there, so it can't scale
FailedGetObjectMetric the metric isn't there, so it can't scale
FailedGetExternalMetric the metric from outside isn't there, so it can't scale
FailedGetContainerResourceMetric it can't see how much the container uses. metrics-server is missing, or it has no resources.requests
FailedGetScale what it should scale isn't there, or it isn't allowed to look at it
FailedRescale the number of pods couldn't be changed
?TooManyReplicas it wants more pods than maxReplicas allows
?TooFewReplicas it wants fewer pods than minReplicas allows
# jobs and cronjobs
BackoffLimitExceeded its pods failed more often than backoffLimit allows, which is 6 times if nothing is set | kubectl logs and the exit code of the failed pods say why
MaxFailedIndexesExceeded more parts of the job failed than maxFailedIndexes allows
?FailedIndexes some parts of the job failed
UnparseableSchedule the schedule of the cronjob can't be read
?UnknownTimeZone the timeZone of the cronjob doesn't exist
?UnexpectedJob the cronjob found a job that it didn't start
?MissingJob a job of the cronjob is gone, so somebody may have deleted it
MissSchedule the cronjob couldn't start in time, so this run was left out
TooManyMissedTimes the cronjob missed more than 100 starts, so something is off with its schedule, its startingDeadlineSeconds or a clock
JobAlreadyActive the last run still goes on, and concurrencyPolicy: Forbid leaves this one out
# volumes and claims
FailedMount a volume couldn't be mounted, for example because a secret or a configmap isn't there
FailedAttachVolume the disk couldn't be attached to the node, often because another node still has it
FailedMapVolume the disk couldn't be handed to the pod
?FailedBinding no volume fits the claim, and there's no storageclass that makes one
?ProvisioningFailed the volume couldn't be made. the message comes from the driver of the storage
ClaimLost the volume of the claim is gone, and its data too
ClaimMisbound two claims want the same volume, and this one doesn't get it
?VolumeMismatch the claim and the volume it names don't fit together
VolumeFailedDelete the disk couldn't be deleted
VolumeResizeFailed the disk couldn't grow
FileSystemResizeFailed the disk grew, but the file system on it didn't
FileSystemResizePending the disk is bigger now, and the file system on it grows once a pod mounts it
# the network and services
FailedCreatePodSandBox the pod couldn't get its network, often because the network plugin (cni) isn't ready or has no addresses left
CreatePodSandboxError the pod couldn't get its network, often because the network plugin (cni) isn't ready or has no addresses left
KillPodSandboxError the network of the pod couldn't be taken down
NetworkNotReady the node has no network for pods yet, because its network plugin (cni) is missing or hasn't started
NetworkPluginNotReady the node has no network for pods yet, because its network plugin (cni) is missing or hasn't started
SandboxChanged the network of the pod is gone or changed, so all of its containers start again
DNSConfigForming the pod has more dns servers or search domains than it may have, so some were left out
MissingClusterDNS kubelet doesn't know the address of the cluster's dns, so pods use the one of the node
FailedToUpdateEndpoint the list of pods behind a service couldn't be updated. it tries again
FailedToUpdateEndpointSlices the list of pods behind a service couldn't be updated. it tries again
SyncLoadBalancerFailed the cloud couldn't make or change the load balancer
LoadBalancerMixedProtocolNotSupported this cloud can't have tcp and udp behind one load balancer
# nodes
SchedulingDisabled it gets no new pods, because of kubectl cordon or drain | kubectl uncordon turns that off again
NodeNotSchedulable the node gets no new pods, because of kubectl cordon or drain | kubectl uncordon turns that off again
NodeNotReady the node stopped reporting or isn't healthy. most pods leave it after 5 minutes
NodeStatusUnknown the node stopped reporting, so it's off, stuck or cut off
NodeStatusNeverUpdated the node never reported anything
NodeHasDiskPressure the node is low on disk, so it removes old images and may throw pods out
NodeHasInsufficientMemory the node is low on memory, so it may throw pods out
NodeHasInsufficientPID the node is running out of process ids, so it may throw pods out
KubeletHasDiskPressure the node is low on disk, so it removes old images and may throw pods out
KubeletHasInsufficientMemory the node is low on memory, so it may throw pods out
KubeletHasInsufficientPID the node is running out of process ids, so it may throw pods out
KubeletNotReady the node isn't ready. often its network plugin is missing
KubeletSetupFailed kubelet couldn't start on the node
SystemOOM the node itself ran out of memory, and the kernel ended a program
EvictionThresholdMet the node is low on memory or disk, so it cleans up and may throw pods out
ImageGCFailed old images couldn't be removed to free some disk
FreeDiskSpaceFailed removing old images didn't free enough disk, so something else fills it
InvalidDiskCapacity the disk for images has the size 0, which is normal for a moment when a node starts
ContainerGCFailed old containers couldn't be removed
CIDRNotAvailable no addresses are left for the pods of this node
CIDRAssignmentFailed the node couldn't get addresses for its pods
# namespaces and the api
NamespaceDeletionDiscoveryFailure an api in the cluster doesn't answer, so nobody can tell if the namespace is empty | kubectl get apiservices shows the one that isn't available
NamespaceDeletionContentFailure something in the namespace couldn't be deleted
NamespaceContentRemaining there are still things in the namespace
NamespaceFinalizersRemaining something in the namespace has a finalizer, and whoever should take it away hasn't | the message names the finalizer and what has it
SomeFinalizersRemain something in the namespace has a finalizer, and whoever should take it away hasn't
MissingEndpoints no pod behind this part of the api is ready | kubectl get pods in the namespace of its service shows what's wrong with them
EndpointsNotFound there are no pods behind this part of the api
FailedDiscoveryCheck this part of the api doesn't answer | often metrics-server or the network between it and the control plane
?ServiceNotFound the service behind this part of the api isn't there
]]

-- everything is fine or nothing is known to be wrong, so these don't get a note
M.fine = [[
# events and conditions that are fine
KubeletReady the node is healthy
KubeletHasSufficientMemory the node has enough memory
KubeletHasNoDiskPressure the node has enough disk
KubeletHasSufficientPID the node has enough process ids
NodeHasSufficientMemory the node has enough memory
NodeHasNoDiskPressure the node has enough disk
NodeHasSufficientPID the node has enough process ids
?NodeReady the node is healthy and takes pods
NodeSchedulable the node takes new pods again
?RegisteredNode a controller knows the node now
?RemovingNode the node is gone from the cluster
?DeletingNode the machine is gone, so its node gets deleted
NodeAllocatableEnforced the node keeps some memory and cpu for itself
?MemoryPressure whether the node is low on memory
DiskPressure whether the node is low on disk
PIDPressure whether the node is running out of process ids
?NetworkUnavailable whether the network of the node is missing
MinimumReplicasAvailable enough pods are ready
NewReplicaSetAvailable the new version runs everywhere, so the rollout is done
NewReplicaSetCreated the rollout has started
FoundNewReplicaSet it goes on with a rollout that had started already
ReplicaSetUpdated the rollout goes on
?DeploymentPaused nothing gets rolled out until kubectl rollout resume
?DeploymentResumed changes get rolled out again
ScalingReplicaSet the number of pods changes, for a rollout or because somebody asked for it
?SuccessfulCreate it made a pod or a job
?SuccessfulDelete it removed a pod or a job
SuccessfulRescale the number of pods was changed because of the load
SucceededRescale the number of pods was changed because of the load
SucceededGetScale it knows how many pods there are now
ReadyForNewScale it may change the number of pods again
ValidMetricFound it knows how busy the pods are
DesiredWithinRange the number of pods it wants is between minReplicas and maxReplicas
ScaleDownStabilized it waits a little before it takes pods away, so the number doesn't jump
SufficientPods enough pods are ready, so some may be taken away
SawCompletedJob the job of a cronjob is done
?SuccessCriteriaMet the job has what it needs, so the rest of its pods gets stopped
CompletionsReached enough pods of the job ended well
PodCompleted all of its containers are done
PodScheduled whether the pod has a node
PodReadyToStartContainers whether the network and the volumes of the pod are there
ExternalProvisioning it waits for the driver of the storage to make the volume
?ProvisioningSucceeded the volume is there
SuccessfulAttachVolume the disk is attached to the node
SuccessfulMountVolume the volume is mounted
VolumeResizeSuccessful the disk is bigger now
FileSystemResizeSuccessful the file system is as big as the disk now
WaitForFirstConsumer the volume gets made once a pod uses the claim, so that it's near the pod. until then the claim is pending
WaitForPodScheduled the volume gets made once the pod has a node
EnsuringLoadBalancer the cloud makes or changes the load balancer
EnsuredLoadBalancer the load balancer is there
?LeaderElection one copy of a controller is in charge now, and the others wait
ContainersReady whether all of its containers are ready
# settings
IfNotPresent gets the image only if the node doesn't have it, so after a change under the same tag nodes keep the old one
ClusterFirst asks the dns of the cluster first, and the one of the node for all other names. that's the default
ClusterFirstWithHostNet asks the dns of the cluster first, for pods with hostNetwork
FallbackToLogsOnError if it fails and wrote no message, the end of its log counts as the message
NoSchedule pods that don't tolerate this taint don't get onto the node. the ones that are there stay
PreferNoSchedule pods that don't tolerate this taint get onto the node only if there's no better one
NoExecute pods that don't tolerate this taint have to leave the node, and new ones don't get there
DoNotSchedule the pod waits if no node fits
ScheduleAnyway the pod still gets a node if none fits
ReadWriteOnce one node at a time can use the volume. several pods on that node can share it
ReadOnlyMany many nodes can use the volume, but only read it
ReadWriteMany many nodes can read and write the volume at the same time
ReadWriteOncePod only one pod in the whole cluster can use the volume
PreemptLowerPriority if there's no room, less important pods have to go. that's the default
ImplementationSpecific the ingress controller decides how the path matches
DirectoryOrCreate a folder on the node, which gets made if it isn't there
FileOrCreate a file on the node, which gets made if it isn't there
OnRootMismatch changes the owner of all files only if the folder at the top has the wrong one, which is a lot faster
RuntimeDefault the filter of containerd or docker, which blocks rare and risky system calls
RestartAllContainers starts all containers of the pod again
IfHealthyBudget a drain may take away pods that aren't ready only if enough others are healthy
requiredDuringSchedulingIgnoredDuringExecution has to be true when the pod gets its node, and doesn't matter anymore after that
preferredDuringSchedulingIgnoredDuringExecution the scheduler tries to make this true, but takes another node if it can't
]]

-- the kind of words that stand in the status column of kubectl get pods, or behind a reason
M.status = [[
?Pending no node has taken it yet, or its images are still on the way | kubectl describe pod says what it waits for
?Terminating it's about to go, and has 30 seconds to stop if terminationGracePeriodSeconds isn't set | if it stays, its node is gone or a finalizer holds it
Evicted the node ran low on memory or disk, so the pod had to go | kubectl describe pod says what was missing, and how much each container used
?Error it ended with an exit code that isn't 0 | kubectl logs shows what it wrote, and kubectl describe pod has the exit code
StartError its command couldn't be started, often because it isn't in the image
?DeadlineExceeded it ran longer than activeDeadlineSeconds allows
?Preempting it made room for a pod that the cluster can't do without
?Preempted a pod with a higher priority needed its place
NodeAffinity its nodeSelector or nodeAffinity doesn't fit the labels of the node
NodePorts another pod on the node already uses the same port
?Shutdown the node was shutting down
?Terminated the node was shutting down, so the pod was stopped
?Unknown its node stopped answering, so nobody knows how it is
?Failed its containers ended, at least one of them with an error, and they don't start again
?NotReady some of its containers are done and the others aren't ready
FailedCreate a pod couldn't be created, often because of a quota, a policy or a webhook
?FailedDelete a pod couldn't be deleted
PodFailurePolicy a rule in podFailurePolicy ended the job
?Rebooted the node was restarted
FailedSync the pod isn't the way it should be, the message says why
?FailedValidation something in the pod isn't valid, the message says what
InspectFailed the image couldn't be read
AlreadyMountedVolume the volume was mounted already
ProbeWarning the probe got an odd answer, like a redirect to somewhere else
NoPods no pod has the labels that the budget looks for
DisruptionBlocked karpenter would like to remove the node, but something on it doesn't allow that
]]

-- the same, but nothing is wrong
M.calm = [[
?Running it runs
?Completed it ended with exit code 0, so it did its work
?Succeeded all of its containers ended with exit code 0
?Scheduled the pod has a node now
?Pulling the node gets the image
?Pulled the image is on the node
?Created the container is there, and starts next
?Started the container runs
?Killing the container gets stopped
?Starting kubelet or another program of the node started
?Suspended the job is on hold
?Resumed the job goes on
?SuccessPolicy a rule in successPolicy says the job has what it needs
]]

-- behind Normal or Warning, when the message doesn't say more
M.events = {
  Failed = 'the image or the container has a problem, the message says which',
  BackOff = 'it failed before, so kubernetes waits before the next try',
  Unhealthy = 'a probe failed, the message says which one',
}

-- settings with words that mean something else elsewhere: the setting, the word and what it does
M.settings = [[
imagePullPolicy Always asks the registry before every start, and only gets what changed
imagePullPolicy Never never gets the image, so it has to be on the node
restartPolicy Always starts again whenever it ends. that's the default. on an init container it makes a sidecar
restartPolicy OnFailure starts again only if it ended with an error
restartPolicy Never doesn't start again. a job makes a new pod instead
dnsPolicy Default uses the dns of the node. despite the name, the default is ClusterFirst
dnsPolicy None only uses what's in dnsConfig
terminationMessagePolicy File what's in /dev/termination-log when it ends counts as the message
effect None the taint has no effect
operator Exists the key has to be there, the value doesn't matter
operator DoesNotExist the key must not be there
operator Equal the key and the value have to be the same
operator In the value has to be one of these
operator NotIn the value must not be one of these
operator Gt the value has to be a bigger number
operator Lt the value has to be a smaller number
concurrencyPolicy Allow a new run starts even if the last one still goes on. that's the default
concurrencyPolicy Forbid if the last run still goes on, the new one gets left out
concurrencyPolicy Replace if the last run still goes on, it gets stopped for the new one
completionMode Indexed each pod gets its own number, in JOB_COMPLETION_INDEX
completionMode NonIndexed all pods are the same. that's the default
podReplacementPolicy Failed makes a new pod only once the old one is really gone
externalTrafficPolicy Local only nodes with such a pod answer, and the pod sees the real address of the client
externalTrafficPolicy Cluster every node passes it on, but the pod sees the address of a node instead of the client's. that's the default
internalTrafficPolicy Local only uses pods on the same node, and fails if there are none
internalTrafficPolicy Cluster uses all pods, on every node. that's the default
sessionAffinity ClientIP the same client gets the same pod for 3 hours, if timeoutSeconds isn't set
sessionAffinity None every connection can get another pod
reclaimPolicy Delete the disk and all its data go away with the claim
reclaimPolicy Retain the disk stays when its claim is deleted, and somebody has to clean it up
reclaimPolicy Recycle deletes the files and offers the disk again. it's deprecated
volumeBindingMode Immediate the volume gets made right away, maybe in a zone where the pod can't run
volumeMode Filesystem the pod gets a folder. that's the default
volumeMode Block the pod gets the disk as a device, without a file system
mountPropagation Bidirectional mounts that the container makes show up on the node and in other pods, so it has to be privileged
mountPropagation HostToContainer mounts that the node makes later show up in the container too
type RollingUpdate replaces the pods a few at a time, so some always run
type Unconfined nothing gets blocked
unhealthyPodEvictionPolicy AlwaysAllow a drain may take away pods that aren't ready, even if the budget has no room
podReplacementPolicy TerminatingOrFailed makes a new pod as soon as the old one starts to stop
medium Memory the folder is kept in memory, and what's in it counts for the memory limit
type Recreate stops all old pods before the new ones start, so there's a gap
type OnDelete a pod gets the new version only when you delete it
type ClusterIP only reachable from inside of the cluster. that's the default
type NodePort opens a port from 30000 to 32767 on every node
type LoadBalancer asks the cloud for an address that can be reached from outside
type ExternalName only a dns name that leads somewhere else
type Opaque any data. that's the default for a secret
type Localhost a profile from a file on the node
type Directory a folder that has to be on the node already
type File a file that has to be on the node already
type Socket a socket that has to be on the node already
type CharDevice a device that has to be on the node already
type BlockDevice a disk that has to be on the node already
podManagementPolicy OrderedReady starts one pod at a time, and waits until it's ready. that's the default
podManagementPolicy Parallel starts and stops all pods at once
pathType Prefix the path and everything below it. /a fits /a/b, but not /ab
pathType Exact only exactly this path
qosClass BestEffort it has no requests and no limits, so it's the first to go when the node runs low on memory
qosClass Burstable it has some requests or limits. it goes after BestEffort when the node runs low on memory
qosClass Guaranteed its requests are the same as its limits, so it's the last to go when the node runs low on memory
preemptionPolicy Never it waits for room, and no other pod has to go for it
procMount Default some paths in /proc are hidden or read-only. that's the default
procMount Unmasked nothing in /proc is hidden, which containers inside of containers need
mountPropagation None later mounts on one side don't show up on the other. that's the default
fsGroupChangePolicy Always changes the owner of all files at every start, which takes long on big volumes. that's the default
failurePolicy Fail if the webhook doesn't answer, nothing it looks at can be created or changed
failurePolicy Ignore if the webhook doesn't answer, it goes on without it
action FailJob ends the whole job at once
action FailIndex ends only this part of the job
action Count counts for backoffLimit, like without a rule
action Ignore doesn't count for backoffLimit, and a new pod starts
whenScaled Delete deletes the volumes when there are fewer pods
whenScaled Retain keeps the volumes when there are fewer pods. that's the default
whenDeleted Delete deletes the volumes with the statefulset
whenDeleted Retain keeps the volumes when the statefulset is deleted. that's the default
updateMode Off only says what it would change
updateMode Initial only changes new pods
updateMode Recreate stops pods to change them
propagationPolicy Foreground deletes what it owns first, then the thing itself
propagationPolicy Background deletes the thing first, and what it owns after that. that's the default
propagationPolicy Orphan keeps what it owns
trafficDistribution PreferClose uses pods in the same zone if there are any
trafficDistribution PreferSameZone uses pods in the same zone if there are any
trafficDistribution PreferSameNode uses pods on the same node if there are any
ipFamilyPolicy SingleStack only ipv4 or only ipv6
ipFamilyPolicy PreferDualStack ipv4 and ipv6 if the cluster has both
ipFamilyPolicy RequireDualStack ipv4 and ipv6, or it fails
nodeAffinityPolicy Honor only counts nodes that the pod may run on. that's the default
nodeAffinityPolicy Ignore counts all nodes
nodeTaintsPolicy Honor only counts nodes whose taints the pod tolerates
nodeTaintsPolicy Ignore counts all nodes. that's the default
]]

-- other names of the same settings, in lowercase
M.same = { pullpolicy = 'imagepullpolicy', persistentvolumereclaimpolicy = 'reclaimpolicy', strategytype = 'type' }

-- short names of the access modes in kubectl get pvc
M.modes = { RWO = 'ReadWriteOnce', ROX = 'ReadOnlyMany', RWX = 'ReadWriteMany', RWOP = 'ReadWriteOncePod' }

-- the state of volumes and claims
M.volumes = [[
Bound the claim and the volume belong together, so a pod can use it
Released the claim is gone, but the volume can't be used again until somebody cleans it up
Available nobody has claimed the volume yet
Lost the volume of the claim is gone
Pending there's no volume for the claim yet | kubectl describe pvc says what it waits for
]]

-- labels, annotations, taints and finalizers
M.labels = [[
node.kubernetes.io/not-ready the node isn't ready
node.kubernetes.io/unreachable the node stopped answering
node.kubernetes.io/unschedulable kubectl cordon or drain marked the node
node.kubernetes.io/memory-pressure the node is low on memory
node.kubernetes.io/disk-pressure the node is low on disk
node.kubernetes.io/pid-pressure the node is running out of process ids
node.kubernetes.io/network-unavailable the network of the node isn't there yet
node.kubernetes.io/out-of-service somebody said that the node won't come back, so its pods and disks may move
node.cloudprovider.kubernetes.io/uninitialized the cloud hasn't set up the node yet
node.cloudprovider.kubernetes.io/shutdown the machine is switched off in the cloud
node-role.kubernetes.io/control-plane the node runs the control plane of the cluster
node-role.kubernetes.io/master the old name of node-role.kubernetes.io/control-plane. kubeadm doesn't use it anymore
node.kubernetes.io/instance-type what sort of machine the node is, like m5.large
node.kubernetes.io/exclude-from-external-load-balancers load balancers of the cloud don't send anything to this node
node.kubernetes.io/windows-build the build number of windows on the node
topology.kubernetes.io/zone the zone that the node or the disk is in
topology.kubernetes.io/region the region that the node or the disk is in
kubernetes.io/hostname the name of the node
kubernetes.io/os linux or windows
kubernetes.io/arch the processor of the node, like amd64 or arm64
kubernetes.io/metadata.name the name of the namespace, set by kubernetes, so policies can select it
kubernetes.io/change-cause why it was changed, for kubectl rollout history
kubernetes.io/service-name the service that this list of pods belongs to
kubernetes.io/service-account.name the service account that the token is for
kubernetes.io/ingress.class the old way to pick an ingress controller. it's spec.ingressClassName now
kubernetes.io/ingress-bandwidth how much the pod may receive, if the network plugin supports it
kubernetes.io/egress-bandwidth how much the pod may send, if the network plugin supports it
kubernetes.io/config.mirror the pod comes from a file on the node, so deleting it here doesn't stop it
kubernetes.io/config.source where kubelet has the pod from: the api, or a file on the node
kubernetes.io/pvc-protection the claim stays until no pod uses it anymore
kubernetes.io/pv-protection the volume stays until its claim is gone
kubernetes.io/no-provisioner nothing makes volumes here, so somebody has to make them by hand
kubernetes.io/tls a certificate and its key, in tls.crt and tls.key
kubernetes.io/dockerconfigjson a login for registries, for imagePullSecrets
kubernetes.io/dockercfg a login for registries in the old format
kubernetes.io/service-account-token a token of a service account that never ends. newer clusters give pods short ones instead
kubernetes.io/basic-auth a username and a password
kubernetes.io/ssh-auth a private key for ssh
bootstrap.kubernetes.io/token a token that new nodes join the cluster with
beta.kubernetes.io/os the old name of kubernetes.io/os
beta.kubernetes.io/arch the old name of kubernetes.io/arch
beta.kubernetes.io/instance-type the old name of node.kubernetes.io/instance-type
failure-domain.beta.kubernetes.io/zone the old name of topology.kubernetes.io/zone
failure-domain.beta.kubernetes.io/region the old name of topology.kubernetes.io/region
app.kubernetes.io/name the name of the app, like mysql
app.kubernetes.io/instance the name of this one installation of it, like shop-mysql
app.kubernetes.io/version the version of the app
app.kubernetes.io/component what part of the app this is, like database
app.kubernetes.io/part-of the bigger app that it belongs to
app.kubernetes.io/managed-by what takes care of it, like helm. changes by hand get lost with the next update
kubectl.kubernetes.io/last-applied-configuration what kubectl apply sent the last time, so it can see what you took out since then
kubectl.kubernetes.io/restartedAt kubectl rollout restart set this, because a change here makes all pods start again
kubectl.kubernetes.io/default-container the container that kubectl logs and exec use if you don't name one
deployment.kubernetes.io/revision the number of this version, for kubectl rollout undo --to-revision
deployment.kubernetes.io/desired-replicas how many pods the deployment wants
deployment.kubernetes.io/max-replicas how many pods it may have during a rollout
statefulset.kubernetes.io/pod-name the name of the pod, so a service can lead to just this one
apps.kubernetes.io/pod-index the number of the pod in its statefulset
batch.kubernetes.io/job-name the job that made the pod
batch.kubernetes.io/controller-uid the id of the job that made the pod
batch.kubernetes.io/job-completion-index which part of the job this pod does
batch.kubernetes.io/job-tracking a job counts its pods with this. they stay until they're counted
batch.kubernetes.io/cronjob-scheduled-timestamp when the cronjob should have started this job
cronjob.kubernetes.io/instantiate somebody started this job by hand from a cronjob
controller.kubernetes.io/pod-deletion-cost pods with a lower number go first when there should be fewer
cluster-autoscaler.kubernetes.io/safe-to-evict whether the pod may be moved when the cluster gets smaller
storageclass.kubernetes.io/is-default-class claims that don't name a storageclass get this one
ingressclass.kubernetes.io/is-default-class ingresses that don't name a class get this one
volume.kubernetes.io/selected-node the node that the volume gets made for
volume.kubernetes.io/storage-provisioner the driver that makes the volume
pv.kubernetes.io/bind-completed the claim has its volume
pv.kubernetes.io/bound-by-controller kubernetes picked the volume, not you
pv.kubernetes.io/provisioned-by the driver that made the volume
endpointslice.kubernetes.io/managed-by what keeps this list of pods up to date
service.kubernetes.io/headless a service without an address of its own. its name leads to the pods
service.kubernetes.io/topology-mode whether the service prefers pods in the same zone
service.kubernetes.io/load-balancer-cleanup the service stays until its load balancer in the cloud is gone
pod-security.kubernetes.io/enforce pods that break these rules don't get created
pod-security.kubernetes.io/audit pods that break these rules get into the audit log
pod-security.kubernetes.io/warn whoever creates pods that break these rules sees a warning
rbac.authorization.kubernetes.io/autoupdate kubernetes changes this role back when its api server starts
seccomp.security.alpha.kubernetes.io/pod does nothing anymore. it's seccompProfile in the securityContext now
scheduler.alpha.kubernetes.io/critical-pod does nothing anymore. it's priorityClassName now
CriticalAddonsOnly only for pods that the cluster can't do without
prometheus.io/scrape many setups of prometheus read the metrics of pods that have this. it isn't part of kubernetes
prometheus.io/port the port that prometheus reads the metrics from
prometheus.io/path the path that prometheus reads the metrics from
helm.sh/chart the chart and its version that made this
helm.sh/hook helm runs this at a certain moment, like before an upgrade, and not with the rest
helm.sh/hook-weight hooks with a lower number run first
helm.sh/hook-delete-policy when helm deletes the hook again
helm.sh/resource-policy with keep, helm uninstall leaves this alone
meta.helm.sh/release-name the helm release that this belongs to
meta.helm.sh/release-namespace the namespace of the helm release
karpenter.sh/do-not-disrupt karpenter leaves the node alone as long as this pod runs
karpenter.sh/capacity-type spot or on-demand
karpenter.sh/nodepool the group of nodes in karpenter
karpenter.sh/disrupted karpenter is about to remove the node
karpenter.sh/unregistered the machine is there, but hasn't joined the cluster yet
nvidia.com/gpu whole graphics cards from nvidia
amd.com/gpu whole graphics cards from amd
eks.amazonaws.com/role-arn pods with this service account get the rights of this aws role
eks.amazonaws.com/nodegroup the group of nodes in eks
eks.amazonaws.com/compute-type fargate, or a hybrid or managed node
cloud.google.com/gke-nodepool the group of nodes in gke
cloud.google.com/gke-spot the machine is cheaper, but google can take it back at any time
kubernetes.azure.com/agentpool the group of nodes in aks
kubernetes.azure.com/scalesetpriority spot machines are cheaper, but azure can take them back at any time
cert-manager.io/cluster-issuer which issuer makes the certificate
cert-manager.io/issuer which issuer makes the certificate
foregroundDeletion it goes away after everything that it owns
]]

-- why the scheduler didn't take some of the nodes, from the messages of its plugins
M.nodes = {
  { '^Insufficient (%S+)$', 'not enough %s left' },
  { '^Too many pods', 'already as many pods as it may run' },
  { 'taint', "a taint that the pod doesn't tolerate" },
  { 'node affinity/selector', 'not the labels that nodeSelector or nodeAffinity asks for' },
  { 'match node selector', 'not the labels that nodeSelector or nodeAffinity asks for' },
  { 'NodeAffinity', 'not the labels that nodeSelector or nodeAffinity asks for' },
  { '^persistentvolumeclaim', "a claim of the pod isn't there" },
  { 'were unschedulable', 'no new pods, because of kubectl cordon or drain' },
  { 'free ports', 'another pod with the same hostPort' },
  { 'existing pods anti%-affinity', "a pod that doesn't want this one near it" },
  { 'anti%-affinity', "a pod that this one doesn't want near it" },
  { 'pod affinity', 'not the pod that this one wants near it' },
  { 'topology spread', 'too many of these pods already, because of topologySpreadConstraints' },
  { 'volume node affinity conflict', 'not where the volume is, for example in another zone' },
  { "PersistentVolume's node affinity", 'not where the volume is, for example in another zone' },
  { 'no available volume zone', 'another zone than the volume' },
  { 'find available persistent volumes', 'no free volume that fits' },
  { 'max volume count', 'already as many disks as it can have' },
  { 'enough free storage', 'not enough free storage' },
  { 'non%-existent pv', 'the volume of a claim is gone' },
  { 'ReadWriteOncePod', 'another pod uses the volume, and only one may' },
  { 'no available disk', 'another pod uses the same disk' },
  { 'requested node name', 'not the node that nodeName asks for' },
}

-- why something failed, from the message. the first one that fits wins
M.why = {
  pull = {
    { 'lookup [%w.:-]+: Try again', "the node can't look up the name of the registry, so its dns has a problem" },
    { 'no such host', "the node can't look up the name of the registry, so the name is wrong or its dns has a problem" },
    { 'server misbehaving', "the node can't look up the name of the registry, so its dns has a problem" },
    { 'emporary failure in name resolution', "the node can't look up the name of the registry, so its dns has a problem" },
    { 'toomanyrequests', 'too many images came from there in a short time. a login gets you more' },
    { '429 Too Many', 'too many images came from there in a short time. a login gets you more' },
    { 'access denied', "the registry wants a login, or it has no image with this name" },
    { 'insufficient_scope', "the registry wants a login, or it has no image with this name" },
    { '[Uu]nauthorized', 'the registry wants a login, or the one in imagePullSecrets is wrong' },
    { 'authentication required', 'the registry wants a login, or the one in imagePullSecrets is wrong' },
    { 'no basic auth', 'the registry wants a login, and there is none in imagePullSecrets' },
    { '403 Forbidden', "the login doesn't allow this image" },
    { 'no match for platform', "the image isn't made for the processor of this node" },
    { 'no matching manifest', "the image isn't made for the processor of this node" },
    { 'HTTP response to HTTPS', 'the registry only speaks http, and the node wants https from it' },
    { 'x509', "the node doesn't trust the certificate of the registry" },
    { 'no space left', 'the disk of the node is full' },
    { 'reading signature', "the node checks signatures, and couldn't get the one of this image" },
    { 'manifest unknown', 'the registry has no image with this tag' },
    { 'not found', 'the registry has no image with this name and tag' },
    { 'i/o timeout', "the node can't reach the registry" },
    { 'connection refused', "the node can't reach the registry" },
    { 'connection reset', 'the connection to the registry broke off' },
    { 'unreachable', "the node can't reach the registry" },
    { 'handshake timeout', "the node can't reach the registry, or only very slowly" },
    { 'deadline exceeded', "the node can't reach the registry, or only very slowly" },
    { 'unexpected status[^%d]*5%d%d', 'the registry itself has a problem' },
    { 'EOF', 'the connection to the registry broke off' },
  },
  network = {
    { 'failed to find plugin', "the network plugin isn't on the node yet. most of them put it there when they start" },
    { 'subnet%.env', "flannel isn't running on the node" },
    { 'calico/nodename', "calico isn't running on the node" },
    { 'no ztunnel connection', "istio's ztunnel isn't running on the node" },
    { 'multus%.sock', "multus isn't running on the node" },
    { 'cilium%.sock', "cilium isn't running on the node" },
    { 'putEndpointIdTooManyRequests', 'cilium has too many new pods at once. it tries again' },
    { 'Cilium API client timeout', "cilium on the node didn't answer in time" },
    { 'no IP addresses available', 'all addresses for pods on this node are taken' },
    { 'failed to assign an IP', 'all addresses for pods on this node are taken' },
    { 'no IP ranges specified', "the network plugin doesn't know which addresses it may use" },
    { 'failed to pull image', "the small image that holds the network of every pod (pause) couldn't be pulled" },
    { 'is reserved for', 'an earlier try for the same pod still goes on, because the node is slow' },
    { 'no runtime for', "what its runtimeClass asks for isn't set up on this node" },
    { '[Uu]nauthorized', "the cluster doesn't take the login of the network plugin anymore" },
    { 'too many open files', 'the node has too many files open' },
    { 'no space left', 'the disk of the node is full' },
    { 'connection refused', "the network plugin doesn't answer, so its own pod on the node has a problem" },
    { 'deadline exceeded', 'it took too long, so the node is busy or the network plugin is stuck' },
  },
  start = {
    { 'executable file not found', "its command isn't in the image, or not in its $PATH" },
    { 'nvidia%-container%-cli', 'the driver of nvidia on the node has a problem' },
    { 'error running hook', 'a program that gets the container ready failed' },
    { 'exec format error', "its program is made for another kind of processor, or it's a script without #! at the top" },
    { 'permission denied', "its command isn't executable (chmod +x), or its user may not run it" },
    { 'read%-only file system', "a mount needs a folder that isn't in the image, and nothing can make it, because the file system is read-only" },
    { '[Nn]ot a directory', 'a file gets mounted on a folder, or a folder on a file' },
    { 'stat [^:]+: no such file', "its command isn't in the image" },
    { 'no space left', 'the disk of the node is full' },
  },
  mount = {
    { 'secret \\?"[^"]*" not found', "there's no secret with this name in its namespace" },
    { 'configmap \\?"[^"]*" not found', "there's no configmap with this name in its namespace" },
    { 'not registered', "the node isn't keeping track of this for the pod. that's normal for a moment after the node started, or while the pod goes away" },
    { 'failed to sync %l+ cache', "the node couldn't get it from the api server in time. it tries again, so that's normal for a moment" },
    { "couldn't propagate object cache", "the node couldn't get it from the api server in time. it tries again, so that's normal for a moment" },
    { 'serviceaccounts \\?"[^"]*" not found', 'its service account is missing' },
    { 'no relationship found between node', "the pod isn't on this node anymore" },
    { 'failed to fetch token: Post', "the node can't reach the api server" },
    { 'has volumeMode Block', 'it wants a folder, but volumeMode: Block only gives it a device' },
    { 'list of registered CSI drivers', "the driver of the storage isn't running on this node, or not yet" },
    { 'references non%-existent', "the secret or configmap doesn't have this key" },
    { 'hostPath type check failed', "the path isn't on the node, or it's something else than its type says" },
    { 'access denied by server', "the nfs server doesn't let this node in" },
    { 'bad superblock', 'the node has no tools for this file system, like nfs-common, or the disk is broken' },
    { 'timed out waiting', 'it waited about 2 minutes for the volume. another event or kubectl describe pvc says why' },
    { 'deadline exceeded', "the driver of the storage didn't answer in time" },
  },
  metrics = {
    { 'could not find the requested resource %(get pods%.metrics', "metrics-server isn't installed" },
    { 'unable to handle the request %(get pods%.metrics', "metrics-server isn't ready" },
    { 'missing request for', "a container has no resources.requests for it, so there's nothing to compare with" },
    { 'no metrics returned', 'there are no numbers about them yet, which is normal in their first minute' },
    { 'did not receive metrics', 'there are no numbers about them yet, which is normal in their first minute' },
  },
  server = {
    { 'no such host', "nobody knows the name in your kubeconfig. the cluster is gone, or it needs a vpn" },
    { 'signed by unknown authority', "the certificate isn't the one from your kubeconfig. the cluster was made again, or a proxy is in between" },
    { 'certificate is valid for', "the certificate is for other names or addresses than the one in your kubeconfig" },
    { 'expired', "a certificate isn't valid anymore, or a clock is wrong" },
    { 'timeout', 'nothing answers at the address in your kubeconfig. the cluster is off, or it needs a vpn' },
    { 'deadline exceeded', 'nothing answers at the address in your kubeconfig. the cluster is off, or it needs a vpn' },
    { 'no route to host', 'nothing answers at the address in your kubeconfig. the cluster is off, or it needs a vpn' },
    { 'EOF', 'the connection broke off, so the api server or a load balancer in front of it has a problem' },
  },
  attach = {
    { 'Multi%-Attach error', 'another node still has the disk, and only one may have it at a time. if that node is gone, it takes 6 minutes until the disk is free' },
    { 'not found', "the disk isn't there anymore, or it's in another zone" },
  },
  claim = {
    { 'storageclass%.storage%.k8s%.io \\?"[^"]*" not found', "there's no storageclass with this name. kubectl get storageclass shows the ones there are" },
  },
  create = {
    { 'exceeded quota', 'the namespace has used up its quota' },
    { 'violates PodSecurity', "the namespace doesn't allow pods like this, because of its pod-security labels" },
    { 'failed calling webhook', "a webhook has to agree to every new pod, and it doesn't answer" },
    { 'security context constraint', "openshift doesn't allow this pod what it asks for (scc)" },
    { 'serviceaccount', 'its service account is missing' },
  },
  probe = {
    { 'CONTAINER_EXITED', 'the container had ended already' },
    { 'container not running', 'the container had ended already' },
    { 'in a stopped state', 'the container had ended already' },
    { ': task %x+ not found', 'the container had ended already' },
    { 'connection refused', 'nothing listens on that port, or not yet' },
    { 'deadline exceeded', 'it took longer than timeoutSeconds, which is 1 second if nothing is set' },
    { 'Client%.Timeout', 'it took longer than timeoutSeconds, which is 1 second if nothing is set' },
    { 'timed out', 'it took longer than timeoutSeconds, which is 1 second if nothing is set' },
    { 'i/o timeout', 'nothing answered on that port' },
    { 'no route to host', 'the pod is gone, or its network is' },
    { 'connection reset', 'the program hung up' },
    { 'executable file not found', "the command of the probe isn't in the image" },
    { 'statuscode: 404', "the app answers, but it doesn't know that path" },
    { 'statuscode: 40[13]', 'the app wants a login for that path' },
    { 'statuscode: 5%d%d', "the app answers, but it says that it's not well" },
  },
}

-- messages in events and errors: what they look like, what they mean or which name means the same, where to look for the reason, and what helps.
-- vague ones only count next to other words about kubernetes, and unless is for lines where something else says more
M.messages = {
  { 'Failed to pull image', "the image couldn't be pulled", 'pull', 'kubectl describe pod has the whole message' },
  { 'Failed create pod sandbox', "the pod couldn't get its network", 'network', 'often the network plugin (cni) is not ready, or it has no addresses left' },
  { 'Failed to create pod sandbox', "the pod couldn't get its network", 'network', 'often the network plugin (cni) is not ready, or it has no addresses left' },
  { 'failed to create containerd task', "it couldn't start", 'start' },
  { 'failed to start container', "it couldn't start", 'start' },
  { 'MountVolume%.%a+ failed', "a volume couldn't be mounted", 'mount' },
  { 'Unable to attach or mount volumes', "a volume couldn't be mounted", 'mount' },
  { 'storageclass%.storage%.k8s%.io \\?"[^"]*" not found', "the volume couldn't be made", 'claim' },
  { 'Multi%-Attach error', "the disk couldn't be attached to the node", 'attach' },
  { 'AttachVolume%.Attach failed', "the disk couldn't be attached to the node", 'attach' },
  { 'Error creating: ', "the pod couldn't be created", 'create' },
  { 'Back%-off restarting failed container', 'CrashLoopBackOff' },
  { 'Back%-off pulling image', 'ImagePullBackOff' },
  { 'Readiness probe failed', 'services send nothing to the pod while this fails', 'probe', 'a pod that was ready has 3 tries, if failureThreshold is not set' },
  { 'Readiness probe errored', 'services send nothing to the pod while this fails', 'probe' },
  { 'Liveness probe failed', 'after 3 of these in a row the container gets restarted', 'probe', 'failureThreshold changes the number' },
  { 'Liveness probe errored', 'the probe itself had a problem', 'probe' },
  { 'Startup probe failed', "it isn't up yet, and gets restarted if this happens failureThreshold times in a row", 'probe' },
  { 'System OOM encountered', 'SystemOOM' },
  { 'unbound immediate PersistentVolumeClaims', 'a claim of the pod has no volume yet', nil, 'kubectl get pvc shows which, and kubectl describe pvc says why' },
  { 'The node was low on resource: memory', 'the node ran low on memory, so the pod had to go' },
  { 'The node was low on resource: ephemeral%-storage', 'the node ran low on disk, so the pod had to go' },
  { 'The node was low on resource: inodes', 'the node had too many files on its disk, so the pod had to go' },
  { 'The node was low on resource: pids', 'the node ran out of process ids, so the pod had to go' },
  { 'The node had condition: %[%w+Pressure', 'the node is low on memory, disk or process ids, so it takes no new pods' },
  { 'runAsNonRoot and image', "the image runs as root, and runAsNonRoot doesn't allow that", nil, 'runAsUser with another number helps, if the program can live with it' },
  { 'no endpoints available for service', "no pod behind the service is ready, or its selector doesn't fit their labels" },
  { 'timed out waiting for the condition', "it waited as long as it may, and it still didn't happen", nil, 'helm waits 5 minutes if --timeout is not set. kubectl get pods shows what is not ready' },
  { 'connection to the server localhost:8080 was refused', 'kubectl found no config, so it tried its own machine', nil, 'it looks for one in $KUBECONFIG and in ~/.kube/config' },
  { 'server API group list: Get \\?"http://localhost:8080', 'kubectl found no config, so it tried its own machine', nil, 'it looks for one in $KUBECONFIG and in ~/.kube/config' },
  { 'The connection to the server %S+ was refused', 'nothing answers at the address in your kubeconfig. the cluster is off, or it has another address now', vague = true },
  { 'Unable to connect to the server', "kubectl can't reach the cluster", 'server', vague = true },
  { 'You must be logged in to the server', "the token or the certificate in your kubeconfig isn't valid, or not anymore" },
  { 'invalid apiVersion \\?"client%.authentication%.k8s%.io/v1alpha1', 'the kubeconfig is too old for this kubectl. for eks, aws eks update-kubeconfig makes a new one' },
  { "server doesn't have a resource type \\?\"[^\"]*\"", "the cluster doesn't know this kind of thing. kubectl api-resources lists the ones it knows" },
  { 'Error from server %(NotFound%): namespaces \\?"[^"]*" not found', "there's no namespace with this name" },
  { 'Error from server %(NotFound%): [%w.-]+ \\?"[^"]*" not found', "there's none with this name, at least not in this namespace. -n picks another one" },
  { 'No resources found in %S+ namespace', '-n picks another namespace, and -A shows all', vague = true },
  { 'waiting to start: trying and failing to pull image', "its image can't be pulled, so there's no log yet" },
  { "waiting to start: image can't be pulled", "its image can't be pulled, so there's no log yet" },
  { 'waiting to start: PodInitializing', "its init containers aren't done, so there's no log yet", nil, 'kubectl logs -c with the name of an init container shows what that one does' },
  { 'previous terminated container \\?"[^"]*" in pod \\?"[^"]*" not found', "the container hasn't been restarted here, so there's no log of a run before" },
  { 'Metrics API not available', "metrics-server isn't installed, or isn't ready yet" },
  { 'unable to handle the request %(get %S*metrics', "metrics-server or the adapter that answers for it isn't ready" },
  { 'could not find the requested resource %(get %S*metrics', "nothing in the cluster has metrics like this. metrics-server has the ones for cpu and memory" },
  { 'field is immutable', "this can't be changed later. the old one has to be deleted first", vague = true },
  { 'the object has been modified', 'something else changed it in between. trying again mostly helps', vague = true },
  { 'no matches for kind \\?"[^"]*"', "the cluster doesn't know this kind of thing. its crd isn't installed, or its version is an old one", unless = 'in version' },
  { 'another operation %(install/upgrade/rollback%) is in progress', 'an earlier run of helm still goes on or was cut off', nil, 'helm history shows it, and helm rollback to the version before gets it going again' },
}

-- what programs in containers write before they end
M.last = {
  { 'exec format error', "the program is made for another kind of processor, or it's a script without #! at the top" },
  { 'exec [^:]+: no such file or directory', "the file isn't in the image, or the program in its first line (#!) isn't. windows line ends in a script do that too" },
  { 'env: [^:]+: No such file or directory', "the image doesn't have the program from the first line (#!) of the script" },
  { '%f[%w][%w./_-]+: command not found', "the image doesn't have this program" },
  { 'sh: %d+: [%w./_-]+: not found', "the image doesn't have this program" },
  { '%u*:? ?[Aa]ddress already in use', 'something in the pod uses this port already. all containers of a pod share their ports' },
  { 'bind%(?%)?:? .-[Pp]ermission denied', 'only root may use this port. most images can take one above 1024 instead' },
  { '%u*:? ?[Nn]o space left on device', 'the disk or the volume is full' },
  { '%u*:? ?[Rr]ead%-only file system', 'it may not write there, because of readOnlyRootFilesystem or because the volume is mounted like that. an emptyDir gives it a place' },
  { '%u*:? ?[Pp]ermission denied', "the user of the container may not do that. for files on a volume, fsGroup in the pod's securityContext helps" },
  { 'no such host', "dns doesn't know this name. a service in another namespace needs name.namespace" },
  { 'ENOTFOUND', "dns doesn't know this name. a service in another namespace needs name.namespace" },
  { 'NXDOMAIN', "dns doesn't know this name. a service in another namespace needs name.namespace" },
  { 'Name or service not known', "dns doesn't know this name. a service in another namespace needs name.namespace" },
  { 'Name does not resolve', "dns doesn't know this name. a service in another namespace needs name.namespace" },
  { 'UnknownHostException', "dns doesn't know this name. a service in another namespace needs name.namespace" },
  { 'EAI_AGAIN', "the dns of the cluster didn't answer. its pods are in kube-system" },
  { '[Tt]emporary failure in name resolution', "the dns of the cluster didn't answer. its pods are in kube-system" },
  { 'ECONNREFUSED 127%.0%.0%.1', 'nothing listens there. and here localhost is only the pod itself, so other pods need the name of their service' },
  { 'ECONNREFUSED ::1', 'nothing listens there. and here localhost is only the pod itself, so other pods need the name of their service' },
  { '127%.0%.0%.1[:"\'), ].-[Cc]onnection refused', 'nothing listens there. and here localhost is only the pod itself, so other pods need the name of their service' },
  { 'localhost[:"\'), ].-[Cc]onnection refused', 'nothing listens there. and here localhost is only the pod itself, so other pods need the name of their service' },
  { 'ECONNREFUSED', 'nothing listens there. for a service, none of its pods is ready' },
  { '%[Errno %d+%] Connection refused', 'nothing listens there. for a service, none of its pods is ready' },
  { '[Cc]onnection refused', 'nothing listens there. for a service, none of its pods is ready' },
  { 'ETIMEDOUT', 'nothing answered. often a networkpolicy or a firewall is in between' },
  { 'i/o timeout', 'nothing answered. often a networkpolicy or a firewall is in between' },
  { 'signed by unknown authority', "it doesn't trust whoever signed the certificate. the image needs that ca" },
  { 'self.signed certificate', "it doesn't trust whoever signed the certificate. the image needs that ca" },
  { 'unable to get local issuer certificate', "it doesn't trust whoever signed the certificate. the image needs that ca" },
  { 'certificate has expired', "the certificate isn't valid anymore, or the clock of the node is wrong" },
  { 'password authentication failed', 'the password is wrong. images of databases only read it from env when their data folder is still empty, so a new one has to be set in the database too' },
  { 'Access denied for user', 'the password is wrong. images of databases only read it from env when their data folder is still empty, so a new one has to be set in the database too' },
  { 'JavaScript heap out of memory', "node.js reached its own limit, not the one of the container. --max-old-space-size raises it" },
  { 'OutOfMemoryError: Java heap space', 'java reached its own limit, which is a quarter of what the container may have if nothing is set. -XX:MaxRAMPercentage raises it' },
  { 'serviceaccount:[^"]+\\?" cannot %l+ resource \\?"[^"]+"', 'its service account may not do that. it needs a role that allows it, and a rolebinding' },
  { 'cannot %l+ resource \\?"[^"]+"', 'this user may not do that. it needs a role that allows it, and a rolebinding' },
}

-- versions of the api that are gone, and since when
M.gone = [[
extensions/v1beta1 1.22 Ingress and NetworkPolicy are in networking.k8s.io/v1 now, and Deployment, DaemonSet and ReplicaSet in apps/v1
apps/v1beta1 1.16 it's apps/v1 now
apps/v1beta2 1.16 it's apps/v1 now
policy/v1beta1 1.25 PodDisruptionBudget is in policy/v1 now. PodSecurityPolicy is gone for good, and the labels of pod-security.kubernetes.io do that job
batch/v1beta1 1.25 it's batch/v1 now
autoscaling/v2beta1 1.25 it's autoscaling/v2 now
autoscaling/v2beta2 1.26 it's autoscaling/v2 now
discovery.k8s.io/v1beta1 1.25 it's discovery.k8s.io/v1 now
events.k8s.io/v1beta1 1.25 it's events.k8s.io/v1 now
node.k8s.io/v1beta1 1.25 it's node.k8s.io/v1 now
apiextensions.k8s.io/v1beta1 1.22 it's apiextensions.k8s.io/v1 now
apiregistration.k8s.io/v1beta1 1.22 it's apiregistration.k8s.io/v1 now
authorization.k8s.io/v1beta1 1.22 it's authorization.k8s.io/v1 now
rbac.authorization.k8s.io/v1beta1 1.22 it's rbac.authorization.k8s.io/v1 now
scheduling.k8s.io/v1beta1 1.22 it's scheduling.k8s.io/v1 now
flowcontrol.apiserver.k8s.io/v1beta1 1.26 it's flowcontrol.apiserver.k8s.io/v1 now
flowcontrol.apiserver.k8s.io/v1beta2 1.29 it's flowcontrol.apiserver.k8s.io/v1 now
flowcontrol.apiserver.k8s.io/v1beta3 1.32 it's flowcontrol.apiserver.k8s.io/v1 now
]]

-- these versions are still there, but only for newer things
M.moved = [[
networking.k8s.io/v1beta1 1.22 Ingress and IngressClass
admissionregistration.k8s.io/v1beta1 1.22 MutatingWebhookConfiguration and ValidatingWebhookConfiguration
certificates.k8s.io/v1beta1 1.22 CertificateSigningRequest
coordination.k8s.io/v1beta1 1.22 Lease
storage.k8s.io/v1beta1 1.22 StorageClass, CSIDriver, CSINode and VolumeAttachment
authentication.k8s.io/v1beta1 1.22 TokenReview
]]

return M
